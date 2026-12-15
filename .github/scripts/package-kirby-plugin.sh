#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  printf 'Usage: %s <plugin-checkout> <commit> <version-tag> <output-directory>\n' "$0" >&2
  exit 1
fi

checkout=$1
commit=$(git -C "$checkout" rev-parse --verify --end-of-options "$2^{commit}")
tag=$3
version='(0|[1-9][0-9]*)'
if [[ ! "$tag" =~ ^v$version\.$version\.$version$ ]]; then
  printf 'Expected a version tag such as v1.2.0.\n' >&2
  exit 1
fi

# Kirby falls back to the portion of the Composer package name after the slash.
slug=$(git -C "$checkout" show "$commit:composer.json" | jq -er '
  select(.type == "kirby-plugin")
  | (.extra["installer-name"] // "") as $name
  | if $name == "" then (.name | split("/") | last) else $name end
  | select(type == "string" and test("^[A-Za-z0-9][A-Za-z0-9._-]*\\z"))
')

mkdir -p "$4"
output=$(cd "$4" && pwd)
asset="$output/$slug-$tag.zip"
staging=$(mktemp -d)
trap 'rm -rf -- "$staging"' EXIT
mkdir "$staging/$slug"

# Git also honors the plugin's export-ignore rules in the archived commit.
exclusions=(
  ':(exclude,top).editorconfig'
  ':(exclude,top).gitattributes'
  ':(exclude,top).github'
  ':(exclude,top).gitignore'
  ':(exclude,top,glob).php-cs-fixer*.php'
  ':(exclude,top).yarnrc.yml'
  ':(exclude,top)mago.toml'
  ':(exclude,top)node_modules'
  ':(exclude,top)package.json'
  ':(exclude,top)package-lock.json'
  ':(exclude,top,glob)phpstan*.neon*'
  ':(exclude,top,glob)phpunit*.xml*'
  ':(exclude,top,glob)psalm*.xml*'
  ':(exclude,top)tests'
  ':(exclude,top)tools'
  ':(exclude,top)vendor'
  ':(exclude,top)yarn.lock'
)
git -C "$checkout" archive "$commit" -- . "${exclusions[@]}" | tar -xf - -C "$staging/$slug"

(
  cd "$staging/$slug"
  test -f index.php
  composer install --no-dev --optimize-autoloader --no-interaction --no-progress >&2
  test -f vendor/autoload.php
  # The lock has served its purpose and can contain development package metadata.
  rm -f composer.lock
)

# Build a new archive before moving it into place. Store symlinks as links.
(
  cd "$staging"
  zip -q -X -y -r "$slug-$tag.zip" "$slug"
)
unzip -tq "$staging/$slug-$tag.zip" >&2
mv -- "$staging/$slug-$tag.zip" "$asset"
printf '%s\n' "$asset"
