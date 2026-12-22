#!/usr/bin/env bash
# Starts a build in COPR by its webhook and waits for the result. No API token is needed.
# COPR_WEBHOOK=<secret URL> ci/copr.sh <owner> <project>
set -euo pipefail
name=asus-numberpad-driver
owner=$1 project=$2

last() {
    curl -fsS --retry 3 "https://copr.fedorainfracloud.org/api_3/build/list/?ownername=$owner&projectname=$project&packagename=$name&limit=1" |
        python3 -c 'import json,sys; b=json.load(sys.stdin)["items"]; print(b[0]["id"], b[0]["state"]) if b else print(0, "none")'
}

read -r before _ <<<"$(last)"
curl -fsS --retry 3 -o /dev/null -X POST "$COPR_WEBHOOK"
echo "Build requested in $owner/$project"

for _ in $(seq 120); do
    sleep 30
    read -r id state <<<"$(last)"
    [ "$id" -gt "$before" ] || continue
    echo "$id $state"
    case $state in
        succeeded) exit 0 ;;
        failed|canceled|skipped) echo "https://copr.fedorainfracloud.org/coprs/build/$id" >&2; exit 1 ;;
    esac
done
echo "Build was not finished in time" >&2
exit 1
