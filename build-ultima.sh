#!/usr/bin/env bash
# Build the Ultima workstation into ultima/ from wbic16/time-computer.
#
# Clones time-computer at the pinned revision, runs its build.sh
# (which itself pins wbic16/bux and embeds the Phext, Inc. ROM),
# verifies the WASM headlessly, and copies the static dist
# (index.html, ultima.js, bux.wasm) into ultima/ in this repo.
# Commit the result; the deploy then carries it like every other
# file. Bump TC_REV to move the workstation forward.
#
# Copyright (c) 2026 Phext, Inc. MIT license.
set -euo pipefail
cd "$(dirname "$0")"

TC_REV="e2c0dede0f485a7ff00aee064890ac67a4817c5ec5ad70138c43577722649241"

rm -rf build/time-computer
mkdir -p build
git clone git@github.com:wbic16/time-computer.git build/time-computer
cd build/time-computer
git checkout --detach "$TC_REV"
./build.sh
node scripts/verify.mjs dist/bux.wasm
cd ../..

mkdir -p ultima
cp build/time-computer/dist/index.html \
   build/time-computer/dist/ultima.js \
   build/time-computer/dist/bux.wasm \
   ultima/
echo "ultima/ rebuilt from wbic16/time-computer @ $TC_REV"
