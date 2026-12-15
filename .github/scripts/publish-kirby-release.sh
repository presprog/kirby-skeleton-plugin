#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 5 ]]; then
  printf 'Usage: %s <owner/repository> <tag> <commit> <tag-object> <zip-path>\n' "$0" >&2
  exit 1
fi

repository=$1
tag=$2
commit=$3
tag_object=$4
zip_path=$5
asset=$(basename "$zip_path")
marker="<!-- presprog-kirby-release:$commit -->"
test -f "$zip_path"

verify_tag() {
  local current_tag_object
  # Validation already resolved this immutable Git object to the tested commit.
  current_tag_object=$(gh api "repos/$repository/git/ref/tags/$tag" --jq .object.sha)
  if [[ "$current_tag_object" != "$tag_object" ]]; then
    printf 'Tag %s changed after it was validated for commit %s.\n' "$tag" "$commit" >&2
    exit 1
  fi
}

verify_tag

# Listing releases with write access also finds drafts from an interrupted run.
releases=$(gh api --paginate --slurp "repos/$repository/releases?per_page=100" |
  jq -c --arg tag "$tag" '[.[][] | select(.tag_name == $tag)]')
release_count=$(jq -r length <<< "$releases")
if [[ "$release_count" -gt 1 ]]; then
  printf 'Multiple releases exist for %s. Resolve them before retrying.\n' "$tag" >&2
  exit 1
fi

if [[ "$release_count" -eq 0 ]]; then
  gh release create "$tag" --repo "$repository" --verify-tag --draft \
    --title "$tag" --notes "$marker" --generate-notes
  gh release upload "$tag" "$zip_path" --repo "$repository"
else
  release=$(jq -c '.[0]' <<< "$releases")
  release_asset=$(jq -c --arg asset "$asset" 'first(.assets[] | select(.name == $asset)) // null' <<< "$release")
  asset_state=$(jq -r '.state // "missing"' <<< "$release_asset")

  if [[ $(jq -r .draft <<< "$release") == false ]]; then
    if [[ "$asset_state" == uploaded ]]; then
      printf 'Release %s already has %s. Preserving the published asset.\n' "$tag" "$asset"
      exit 0
    fi
    printf 'Release %s is already published without %s. Review it before retrying.\n' "$tag" "$asset" >&2
    exit 1
  fi

  if ! jq -e --arg marker "$marker" '(.body // "") | contains($marker)' <<< "$release" >/dev/null; then
    printf 'The draft for %s was not created by this workflow for %s.\n' "$tag" "$commit" >&2
    exit 1
  fi

  case "$asset_state" in
    uploaded)
      checksum="sha256:$(shasum -a 256 < "$zip_path" | cut -d ' ' -f 1)"
      if [[ $(jq -r .digest <<< "$release_asset") != "$checksum" ]]; then
        printf 'The draft already has a different %s. Review it before retrying.\n' "$asset" >&2
        exit 1
      fi
      ;;
    starter)
      # GitHub can leave an empty starter asset after a failed upload.
      id=$(jq -er .id <<< "$release_asset")
      gh api --method DELETE "repos/$repository/releases/assets/$id"
      gh release upload "$tag" "$zip_path" --repo "$repository"
      ;;
    missing)
      gh release upload "$tag" "$zip_path" --repo "$repository"
      ;;
    *)
      printf 'Unexpected release asset state: %s\n' "$asset_state" >&2
      exit 1
      ;;
  esac
fi

verify_tag
gh release edit "$tag" --repo "$repository" --draft=false
