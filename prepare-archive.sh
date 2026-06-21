#!/bin/bash
# prepare-archive.sh - Prepare archive for FreeBSD build
# Run this on FreeBSD to create distributable archive

set -e

echo "Creating archive for FreeBSD ISO build..."

# Create distributable tarball
tar -czf ../legacy-freebsd-build.tar.gz \
    --transform 's,^,legacy-freebsd/,' \
    boot/ \
    etc/ \
    src/ \
    config/ \
    docs/ \
    build-full.sh \
    README.md

echo "Archive created: legacy-freebsd-build.tar.gz"
echo ""
echo "On FreeBSD system, extract and run:"
echo "  tar -xzf legacy-freebsd-build.tar.gz"
echo "  cd legacy-freebsd"
echo "  ./build-full.sh"