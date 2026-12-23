#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "usage: $0 <package-name> <destination>" >&2
    exit 2
fi

PACKAGE="$1"
DESTINATION="$2"

mapfile -t DEP_INFO < <(python3 - "$PACKAGE" work/honkers/Cargo.lock <<'PY'
import pathlib
import re
import sys
import tomllib
import urllib.parse

package_name, lock_path = sys.argv[1], sys.argv[2]
lock = tomllib.loads(pathlib.Path(lock_path).read_text())
package = next((p for p in lock["package"] if p["name"] == package_name), None)

if package is None or "source" not in package:
    raise SystemExit(f"{package_name} has no git source in {lock_path}")

source = package["source"]
match = re.match(r"^git\+(https://[^?#]+)(?:\?([^#]+))?(?:#(.+))?$", source)
if not match:
    raise SystemExit(f"Unsupported {package_name} source: {source}")

url, query, rev = match.groups()
params = urllib.parse.parse_qs(query or "")

kind = "default"
ref = "HEAD"
for key in ("tag", "branch", "rev"):
    if key in params:
        kind = key
        ref = params[key][0]
        break
if kind == "default" and rev:
    kind = "commit"
    ref = rev

print(url)
print(kind)
print(ref)
PY
)

if [ "${#DEP_INFO[@]}" -ne 3 ]; then
    echo "Failed to parse dependency information for $PACKAGE" >&2
    exit 1
fi

DEP_URL="${DEP_INFO[0]}"
DEP_REF_KIND="${DEP_INFO[1]}"
DEP_REF="${DEP_INFO[2]}"

if [ -z "$DEP_URL" ] || [ -z "$DEP_REF_KIND" ] || [ -z "$DEP_REF" ]; then
    echo "Incomplete dependency information for $PACKAGE" >&2
    exit 1
fi

echo "$PACKAGE source: $DEP_URL kind=$DEP_REF_KIND ref=$DEP_REF"

rm -rf "$DESTINATION"

case "$DEP_REF_KIND" in
    tag|branch)
        git clone --depth 1 --branch "$DEP_REF" "$DEP_URL" "$DESTINATION"
        ;;
    commit)
        git clone "$DEP_URL" "$DESTINATION"
        git -C "$DESTINATION" checkout "$DEP_REF"
        ;;
    *)
        git clone --depth 1 "$DEP_URL" "$DESTINATION"
        ;;
esac

git -C "$DESTINATION" log -1 --format='%H %ci %s'
