#!/usr/bin/env bash
# Keeps one open issue for a version that waits in the testing COPR, so GitHub sends an email.
# ci/issue.sh open <version>   after a build in the testing COPR (replaces an older open issue)
# ci/issue.sh close            after Publish to stable
# Needs GH_TOKEN and GH_REPO (owner/repository).
set -euo pipefail
label=publish

open_issues() {
    gh issue list --label "$label" --state open --json number --jq '.[].number'
}

case ${1:?open or close} in
open)
    version=${2:?version}
    gh label create "$label" --color 0e8a16 --force \
        --description "A version waits in the testing COPR for Publish to stable" >/dev/null
    for n in $(open_issues); do
        gh issue close "$n" --comment "Replaced by $version."
    done
    owner=${GH_REPO%%/*}
    gh issue create --label "$label" --title "$version is in testing" --body "\
@$owner version $version passed the tests and is built in the testing COPR:
https://copr.fedorainfracloud.org/coprs/${COPR_OWNER:-$owner}/asus-numberpad-driver-testing/

1. Update your laptop: \`sudo dnf upgrade --refresh asus-numberpad-driver\`, then
   \`systemctl --user restart asus-numberpad-driver\` and try the NumberPad.
2. If it works, run [Publish to stable](https://github.com/$GH_REPO/actions/workflows/publish.yml)
   (*Run workflow*). This issue is closed when it is published.

If it does not work, do not publish. The stable COPR keeps the previous version."
    ;;
close)
    version=$(sed -n 's/^Version:[[:space:]]*//p' asus-numberpad-driver.spec)
    for n in $(open_issues); do
        gh issue close "$n" --comment "Version $version is published to the stable COPR."
    done
    ;;
*)
    echo "usage: $0 open <version> | close" >&2
    exit 2
    ;;
esac
