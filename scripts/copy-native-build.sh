#!/usr/bin/env bash
#   Copyright 2026 Neaera Consulting LLC
#
#   Licensed under the Apache License, Version 2.0 (the "License");
#   you may not use this file except in compliance with the License.
#   You may obtain a copy of the License at
#
#       http://www.apache.org/licenses/LICENSE-2.0
#
#   Unless required by applicable law or agreed to in writing, software
#   distributed under the License is distributed on an "AS IS" BASIS,
#   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#   See the License for the specific language governing permissions and
#   limitations under the License.

# Copies the output of a build image (from ./lib and ./generated-jextract[-windows]) to the
# checked-in locations in j2735-2024-ffm-lib, then fails if that changed any checked-in file.
#
# After a local rebuild, run it to put the new binaries and bindings in place, and commit the
# changes it lists.  CI runs it after building each image to check that the checked-in files are
# up to date.  The builds are reproducible, so the files only change if their sources did.
#
# Usage: bash scripts/copy-native-build.sh linux-x64|linux-arm64|windows-x64

set -euo pipefail
cd "$(dirname "$0")/.." || exit 1

lib=j2735-2024-ffm-lib/lib
test_resources=j2735-2024-ffm-lib/src/test/resources/j2735ffm
generated=j2735-2024-ffm-lib/src/main/java/generated

case "${1:-}" in
  linux-x64)
    library=libasnapplication.so cli=convert-v2x bindings=generated-jextract/generated/linux ;;
  linux-arm64)
    # No bindings: the checked-in Linux bindings come from the x64 build.  The arm64 build's
    # differ slightly (wchar_t is unsigned there)
    library=libasnapplication-arm64.so cli=convert-v2x-arm64 bindings= ;;
  windows-x64)
    library=asnapplication.dll cli=convert-v2x.exe bindings=generated-jextract-windows/generated/windows ;;
  *)
    echo "Usage: $0 linux-x64|linux-arm64|windows-x64" >&2
    exit 2 ;;
esac

cp "lib/$library" "$lib/"
cp "lib/$library" "$test_resources/"
cp "lib/$cli" "$lib/"
paths=("$lib/$library" "$test_resources/$library" "$lib/$cli")

if [ -n "$bindings" ]; then
  # Replace the folder's Java files, so a file that's no longer generated shows as deleted
  java="$generated/$(basename "$bindings")"
  rm -f "$java"/*.java
  cp "$bindings"/*.java "$java/"
  paths+=("$java")
fi

# --untracked-files=all lists every new file, such as a newly generated class, whatever the
# status.showUntrackedFiles setting
changes=$(git status --porcelain --untracked-files=all -- "${paths[@]}")
if [ -n "$changes" ]; then
  echo "The build output differs from the checked-in files:"
  echo "$changes"
  git --no-pager diff -- "${paths[@]}"
  exit 1
fi
echo "The checked-in $1 binaries and bindings match the build."
