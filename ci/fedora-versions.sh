#!/usr/bin/env bash
# Prints supported versions of Fedora and rawhide as JSON, e.g. ["44","45","rawhide"]
set -euo pipefail
curl -fsS --retry 3 "https://bodhi.fedoraproject.org/releases/?rows_per_page=100&exclude_archived=true" | python3 -c '
import json, sys
versions = {"rawhide" if r["branch"] == "rawhide" else r["version"]
            for r in json.load(sys.stdin)["releases"]
            if r["id_prefix"] == "FEDORA" and r["version"].isdigit() and r["state"] in ("current", "frozen", "pending")}
assert len(versions) > 1, versions
print(json.dumps(sorted(versions)))'
