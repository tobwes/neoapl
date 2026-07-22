param(
    [Parameter(Mandatory = $true)]
    [string]$TagName,

    [Parameter(Mandatory = $true)]
    [string]$BinaryPath,

    [Alias('d')]
    [switch]$DeleteOld
)

# ==== CONFIGURATION ====
$ProjectID   = "49"          # Replace with your project ID
$GitLabHost  = "https://gitlab.zivatar.de"    # Change if self-hosted
$GitLabHost  = $GitLabHost.TrimEnd('/')
$EncodedProjectID = [Uri]::EscapeDataString($ProjectID)
$EncodedTagName = [Uri]::EscapeDataString($TagName)

$SecureGitLabToken = Read-Host "GitLab Personal Access Token" -AsSecureString
$GitLabTokenPtr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureGitLabToken)
try {
    $GitLabToken = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($GitLabTokenPtr)
}
finally {
    if ($GitLabTokenPtr -ne [IntPtr]::Zero) {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($GitLabTokenPtr)
    }
}

if (-not (Test-Path -LiteralPath $BinaryPath -PathType Leaf)) {
    throw "BinaryPath does not exist or is not a file: $BinaryPath"
}

$CommonHeaders = @{ "PRIVATE-TOKEN" = $GitLabToken }
$BinaryName = Split-Path $BinaryPath -Leaf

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

if ($DeleteOld) {
    Write-Host "Deleting existing release links and uploads for $BinaryName..."

    $ReleaseLinksUrl = "$GitLabHost/api/v4/projects/$EncodedProjectID/releases/$EncodedTagName/assets/links"
    $ExistingLinks = Invoke-RestMethod -Method Get `
        -Uri $ReleaseLinksUrl `
        -Headers $CommonHeaders

    foreach ($Link in @($ExistingLinks | Where-Object { $_.name -eq $BinaryName })) {
        $DeleteLinkUrl = "$ReleaseLinksUrl/$($Link.id)"
        Invoke-RestMethod -Method Delete `
            -Uri $DeleteLinkUrl `
            -Headers $CommonHeaders | Out-Null
    }

    $UploadsListUrl = "$GitLabHost/api/v4/projects/$EncodedProjectID/uploads"
    try {
        $ExistingUploads = Invoke-RestMethod -Method Get `
            -Uri $UploadsListUrl `
            -Headers $CommonHeaders

        foreach ($Upload in @($ExistingUploads | Where-Object { $_.filename -eq $BinaryName })) {
            $DeleteUploadUrl = "$UploadsListUrl/$($Upload.id)"
            Invoke-RestMethod -Method Delete `
                -Uri $DeleteUploadUrl `
                -Headers $CommonHeaders | Out-Null
        }
    }
    catch {
        Write-Warning "Upload cleanup failed or is unsupported by this GitLab version. Continuing with upload."
    }
}

# ==== STEP 1: Upload the file to GitLab ====
$UploadUrl = "$GitLabHost/api/v4/projects/$EncodedProjectID/uploads"

Write-Host "Uploading $BinaryPath to GitLab..."
$UploadResponse = Invoke-RestMethod -Method Post `
    -Uri $UploadUrl `
    -Headers $CommonHeaders `
    -Form @{ file = Get-Item $BinaryPath }

$UploadedFilePath = if ($UploadResponse.full_path) {
    $UploadResponse.full_path
} else {
    $UploadResponse.url
}
$UploadedFileUrl = "$GitLabHost$UploadedFilePath"
Write-Host "File uploaded. URL: $UploadedFileUrl"

# ==== STEP 2: Attach the file to the release ====
$ReleaseAssetUrl = "$GitLabHost/api/v4/projects/$EncodedProjectID/releases/$EncodedTagName/assets/links"

$AssetBody = @{
    name = $BinaryName  # File name
    url  = $UploadedFileUrl
    direct_asset_path = "/binaries/$([Uri]::EscapeDataString($BinaryName))"
} | ConvertTo-Json

Write-Host "Attaching file to release $TagName..."
Invoke-RestMethod -Method Post `
    -Uri $ReleaseAssetUrl `
    -Headers @{
        "PRIVATE-TOKEN" = $GitLabToken
        "Content-Type"  = "application/json"
    } `
    -Body $AssetBody

Write-Host "✅ Binary attached to release $TagName."
