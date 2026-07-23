param(
    [Parameter(Mandatory = $true)]
    [string]$TagName,

    [Alias('d')]
    [switch]$DeleteOld
)

# ==== CONFIGURATION ====
$ProjectID = "49"          # Replace with your project ID
$GitLabHost = "https://gitlab.zivatar.de"    # Change if self-hosted
$GitLabHost = $GitLabHost.TrimEnd('/')
$EncodedProjectID = [Uri]::EscapeDataString($ProjectID)
$EncodedTagName = [Uri]::EscapeDataString($TagName)
$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$DriverSourceRoot = Join-Path $RepoRoot "windows\driver\source"
$DriverBuildRoot = Join-Path $RepoRoot "windows\driver\build"

function Get-PlaintextSecret {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Prompt
    )

    $secureValue = Read-Host $Prompt -AsSecureString
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureValue)
    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    }
    finally {
        if ($ptr -ne [IntPtr]::Zero) {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
        }
    }
}

function Get-ExpectedArtifacts {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SourceRoot,

        [Parameter(Mandatory = $true)]
        [string]$BuildRoot
    )

    $layoutDirs = Get-ChildItem -Path $SourceRoot -Directory | Where-Object { $_.Name -like 'kbd*' } | Sort-Object Name
    $artifacts = @()

    foreach ($layoutDir in $layoutDirs) {
        $layoutName = $layoutDir.Name
        $installReg = Join-Path $BuildRoot "$layoutName`_win10_install.reg"
        $uninstallReg = Join-Path $BuildRoot "$layoutName`_win10_uninstall.reg"

        $artifacts += [PSCustomObject]@{
            Name = "$layoutName`64.zip"
            Path = Join-Path $layoutDir.FullName "$layoutName`64.zip"
            Inputs = @(
                (Join-Path $layoutDir.FullName "x64\$layoutName.dll"),
                (Join-Path $layoutDir.FullName "x86-wow64\$layoutName.dll"),
                $installReg,
                $uninstallReg
            )
        }

        $artifacts += [PSCustomObject]@{
            Name = "$layoutName`32.zip"
            Path = Join-Path $layoutDir.FullName "$layoutName`32.zip"
            Inputs = @(
                (Join-Path $layoutDir.FullName "x86\$layoutName.dll"),
                $installReg,
                $uninstallReg
            )
        }
    }

    return $artifacts
}

function Assert-ArtifactsReady {
    param(
        [Parameter(Mandatory = $true)]
        [object[]]$Artifacts
    )

    foreach ($artifact in $Artifacts) {
        if (-not (Test-Path -LiteralPath $artifact.Path -PathType Leaf)) {
            throw "Missing artifact: $($artifact.Path)"
        }

        $artifactItem = Get-Item -LiteralPath $artifact.Path
        foreach ($inputPath in $artifact.Inputs) {
            if (-not (Test-Path -LiteralPath $inputPath -PathType Leaf)) {
                throw "Artifact input missing for $($artifact.Name): $inputPath"
            }

            $inputItem = Get-Item -LiteralPath $inputPath
            if ($artifactItem.LastWriteTime -lt $inputItem.LastWriteTime) {
                throw "Artifact $($artifact.Name) is stale. It is older than $inputPath."
            }
        }
    }
}

function Remove-ExistingReleaseLink {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ReleaseLinksUrl,

        [Parameter(Mandatory = $true)]
        [hashtable]$Headers,

        [Parameter(Mandatory = $true)]
        [string]$ArtifactName
    )

    $existingLinks = Invoke-RestMethod -Method Get `
        -Uri $ReleaseLinksUrl `
        -Headers $Headers

    foreach ($link in @($existingLinks | Where-Object { $_.name -eq $ArtifactName })) {
        $deleteLinkUrl = "$ReleaseLinksUrl/$($link.id)"
        Invoke-RestMethod -Method Delete `
            -Uri $deleteLinkUrl `
            -Headers $Headers | Out-Null
    }
}

function Remove-ExistingUploads {
    param(
        [Parameter(Mandatory = $true)]
        [string]$UploadsListUrl,

        [Parameter(Mandatory = $true)]
        [hashtable]$Headers,

        [Parameter(Mandatory = $true)]
        [string]$ArtifactName
    )

    try {
        $existingUploads = Invoke-RestMethod -Method Get `
            -Uri $UploadsListUrl `
            -Headers $Headers

        foreach ($upload in @($existingUploads | Where-Object { $_.filename -eq $ArtifactName })) {
            $deleteUploadUrl = "$UploadsListUrl/$($upload.id)"
            Invoke-RestMethod -Method Delete `
                -Uri $deleteUploadUrl `
                -Headers $Headers | Out-Null
        }
    }
    catch {
        Write-Warning "Upload cleanup failed or is unsupported by this GitLab version. Continuing."
    }
}

$GitLabToken = Get-PlaintextSecret -Prompt "GitLab Personal Access Token"
$CommonHeaders = @{ "PRIVATE-TOKEN" = $GitLabToken }

$artifacts = Get-ExpectedArtifacts -SourceRoot $DriverSourceRoot -BuildRoot $DriverBuildRoot
if ($artifacts.Count -eq 0) {
    throw "No kbd*.zip artifacts were discovered under $DriverSourceRoot"
}

Assert-ArtifactsReady -Artifacts $artifacts

# ==== PRECHECK: Verify project and release are reachable ====
$ProjectUrl = "$GitLabHost/api/v4/projects/$EncodedProjectID"
$ReleaseUrl = "$GitLabHost/api/v4/projects/$EncodedProjectID/releases/$EncodedTagName"

try {
    Invoke-RestMethod -Method Get `
        -Uri $ProjectUrl `
        -Headers $CommonHeaders | Out-Null
}
catch {
    throw "GitLab project lookup failed at $ProjectUrl. For private projects, GitLab often returns 404 for an invalid project ID or insufficient token scope."
}

try {
    Invoke-RestMethod -Method Get `
        -Uri $ReleaseUrl `
        -Headers $CommonHeaders | Out-Null
}
catch {
    throw "GitLab release lookup failed for tag '$TagName' at $ReleaseUrl."
}

$UploadUrl = "$GitLabHost/api/v4/projects/$EncodedProjectID/uploads"
$ReleaseAssetUrl = "$GitLabHost/api/v4/projects/$EncodedProjectID/releases/$EncodedTagName/assets/links"

foreach ($artifact in $artifacts) {
    $artifactName = Split-Path $artifact.Path -Leaf

    if ($DeleteOld) {
        Write-Host "Deleting existing release links and uploads for $artifactName..."
        Remove-ExistingReleaseLink -ReleaseLinksUrl $ReleaseAssetUrl -Headers $CommonHeaders -ArtifactName $artifactName
        Remove-ExistingUploads -UploadsListUrl $UploadUrl -Headers $CommonHeaders -ArtifactName $artifactName
    }

    Write-Host "Uploading $($artifact.Path) to GitLab..."
    $uploadResponse = Invoke-RestMethod -Method Post `
        -Uri $UploadUrl `
        -Headers $CommonHeaders `
        -Form @{ file = Get-Item -LiteralPath $artifact.Path }

    $uploadedFilePath = if ($uploadResponse.full_path) {
        $uploadResponse.full_path
    }
    else {
        $uploadResponse.url
    }

    $uploadedFileUrl = "$GitLabHost$uploadedFilePath"
    Write-Host "File uploaded. URL: $uploadedFileUrl"

    $assetBody = @{
        name = $artifactName
        url = $uploadedFileUrl
        direct_asset_path = "/binaries/$([Uri]::EscapeDataString($artifactName))"
    } | ConvertTo-Json

    Write-Host "Attaching $artifactName to release $TagName..."
    Invoke-RestMethod -Method Post `
        -Uri $ReleaseAssetUrl `
        -Headers @{
            "PRIVATE-TOKEN" = $GitLabToken
            "Content-Type" = "application/json"
        } `
        -Body $assetBody | Out-Null
}

Write-Host "All kbd*.zip artifacts were attached to release $TagName."
