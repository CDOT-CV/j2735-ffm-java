#!/bin/bash

# Echo on
set -ex

# Copy the native library and cli executable out to the shared volume
# The library name already includes architecture suffix (e.g., libasnapplication-arm64.so)
cp /build/out/* /build-lib/

# Copy generated files (architecture-independent)
cp -r /build/generated-files/* /generated-files

# Copy the generated Java code to the shared volume.  Clear the previous build's bindings first:
# the folder persists between builds, and a class jextract no longer generates must not be copied
# back to the checked-in bindings by scripts/copy-native-build.sh.  Only the generated folder is
# removed, so the folder's own tracked files stay
rm -rf /generated-jextract/generated
cp -r /build/java-src/* /generated-jextract

# Keep the container running, unless KEEP_ALIVE=false (as in CI, which runs it with
# `docker compose run --rm -e KEEP_ALIVE=false ...` and needs it to exit)
if [ "${KEEP_ALIVE:-true}" != "false" ]; then
  tail -f /dev/null
fi
