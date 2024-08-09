#!/bin/zsh

REPO_DIR="$(dirname "$(dirname "$(realpath "$0")")")"

BASE_URL="https://gitlab-app.zivatar.de"
PAT="$(cat "$REPO_DIR/tokens/upload.pat")"
PROJECT_ID="6"

TAG="$1"
FILE="$2"

response="$(curl \
    --request POST \
    --header "PRIVATE-TOKEN: $PAT" \
    --form "file=@$2" "$BASE_URL/api/v4/projects/$PROJECT_ID/uploads")"

full_url=$(echo "$response" | jq -r '.full_path')
echo "$BASE_URL$full_url"
