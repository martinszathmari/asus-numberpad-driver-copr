#!/usr/bin/env bash
# Updates the spec to the latest (or given) release of the driver. Prints the new version, nothing when
# there is nothing to update.
set -euo pipefail
cd "$(dirname "$0")/.."

name=asus-numberpad-driver
upstream=asus-linux-drivers/$name
new=${1:-$(gh api "repos/$upstream/releases/latest" --jq .tag_name)}
new=${new#v}
[[ $new =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "Unexpected version: $new" >&2; exit 1; }
old=$(sed -n 's/^Version: *//p' $name.spec)

if [ "$(printf '%s\n' "$old" "$new" | sort -V | tail -1)" = "$old" ]; then
    echo "$old is up to date" >&2
    exit 0
fi

archive=$name-$new.tar.gz
tmp=$(mktemp -d)
curl -fsSL --retry 3 -o "$tmp/$archive" "https://github.com/$upstream/archive/v$new/$archive"
(cd "$tmp" && sha256sum "$archive") > sources.sha256

entry="* $(LC_ALL=C date -u '+%a %b %d %Y') $(git config user.name) <$(git config user.email)> - $new-1"
sed -i -e "s/^\(Version: *\).*/\1$new/" -e "s/^\(Release: *\).*/\11%{?dist}/" $name.spec
awk -v entry="$entry" -v text="- Update to $new" \
    '{ print } /^%changelog/ { print entry; print text; print "" }' $name.spec > "$tmp/spec"
cat "$tmp/spec" > $name.spec
echo "$new"
