#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
pages_url=https://sqeezy-53.github.io/school-day-flatpak
legacy_tag=v1.0.1
legacy_sha=b4687914106858e083192244c950c935c92fe62a
app=io.github.sqeezy_53.school-day
ref=app/$app/x86_64/master
output=$root/site
stage=$(mktemp -d "$RUNNER_TEMP/sd-pages.XXXXXXXX")

stage_release() (
  local tag=$1 sha=$2 url=$3 fingerprint=$4 directory=$5 upstream actual
  [[ "$tag" =~ ^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]
  [[ "$sha" =~ ^[0-9a-f]{40}$ ]]
  [[ "$fingerprint" =~ ^([A-Fa-f0-9]{40}|[A-Fa-f0-9]{64})$ ]]
  test "$(gh release view "$tag" --json isDraft,isPrerelease --jq '.isDraft or .isPrerelease')" = false
  upstream=$(git ls-remote https://github.com/sqeezy-53/school-day.git "refs/tags/$tag^{}")
  if [[ -z "$upstream" ]]; then
    upstream=$(git ls-remote https://github.com/sqeezy-53/school-day.git "refs/tags/$tag")
  fi
  test "$(cut -f1 <<<"$upstream")" = "$sha"

  mkdir "$directory"
  cd "$directory"
  gh release download "$tag" -D incoming -p school-day-ostree-signed.tar.gz -p SHA256SUMS -p BUILD.json
  python3 "$root/ci/validate-pages.py" "$tag" "$sha" "$url"
  sed -n 's/^GPGKey=//p' site/school-day.flatpakrepo | base64 --decode > release.pub
  gpg --batch --with-colons --show-keys release.pub > keyinfo
  test "$(awk -F: '$1=="pub" {n++} END {print n+0}' keyinfo)" = 1
  actual=$(awk -F: '$1=="fpr" && !seen++ {print $10}' keyinfo)
  test "$actual" = "${fingerprint^^}"
  ostree --repo=site/repo fsck
)

test "$TAG" != "$legacy_tag"
test "${LEGACY_FINGERPRINT^^}" != "${V2_FINGERPRINT^^}"
export GNUPGHOME="$stage/gnupg"
mkdir -m 700 "$GNUPGHOME"
stage_release "$legacy_tag" "$legacy_sha" "$pages_url/repo/" "$LEGACY_FINGERPRINT" "$stage/legacy"
stage_release "$TAG" "$SOURCE_SHA" "$pages_url/v2/repo/" "$V2_FINGERPRINT" "$stage/current"

test ! -e "$output"
mv "$stage/legacy/site" "$output"
mv "$stage/current/site" "$output/v2"

add_local_remote() {
  local name=$1 directory=$2
  sed "s|^Url=.*|Url=file://$(realpath "$directory/repo")/|" \
    "$directory/school-day.flatpakrepo" > "$stage/$name.flatpakrepo"
  flatpak remote-add --user "$name" "$stage/$name.flatpakrepo"
  test "$(ostree --repo="$FLATPAK_USER_DIR/repo" config get "remote \"$name\".gpg-verify")" = true
}

add_local_remote school-day "$output"
add_local_remote school-day-v2 "$output/v2"
flatpak install --user --noninteractive --no-deps school-day "$app//master"
test "$(flatpak info --user --show-origin "$app")" = school-day
test "$(ostree --repo="$output/repo" rev-parse "$ref")" = \
  "$(flatpak info --user --show-commit "$app")"

# This workflow runs on a fresh runner. Confirm the application ID retains its local data.
data="$HOME/.var/app/$app/data/school-day"
mkdir -p "$data"
printf 'School Day migration verification\n' > "$data/pages-probe.txt"
before=$(sha256sum "$data/pages-probe.txt")
flatpak install --user --noninteractive --no-deps --reinstall school-day-v2 "$app//master"
test "$(flatpak info --user --show-origin "$app")" = school-day-v2
test "$(sha256sum "$data/pages-probe.txt")" = "$before"
test "$(ostree --repo="$output/v2/repo" rev-parse "$ref")" = \
  "$(flatpak info --user --show-commit "$app")"
flatpak update --user --noninteractive --no-deps "$app"
