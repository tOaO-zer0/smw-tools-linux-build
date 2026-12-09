#!/usr/bin/env bash
set -e

echo "Building ASAR..."

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORK_DIR="${RUNNER_TEMP:-/tmp}/asar"
ARTIFACT_DIR="$ROOT_DIR/artifacts/asar"

mkdir -p "$WORK_DIR"
mkdir -p "$ARTIFACT_DIR"

cd "$WORK_DIR"

git clone https://github.com/RPGHacker/asar.git

cd asar
git checkout asar_19

# Copy documentation and license files
for file in LICENSE license-gpl.txt license-lgpl.txt license-wtfpl.txt README.txt; do
    cp "$file" "$ARTIFACT_DIR/"
done

cd src

# 32-bit build
cmake -B build-32 -S . \
    -DCMAKE_C_FLAGS="-m32" \
    -DCMAKE_CXX_FLAGS="-m32" \
    -DCMAKE_EXE_LINKER_FLAGS="-m32" \
    -DCMAKE_SHARED_LINKER_FLAGS="-m32" \
    -DASAR_GEN_EXE=ON \
    -DASAR_GEN_DLL=ON \
    -DASAR_GEN_LIB=OFF

cmake --build build-32 --target asar-standalone asar --parallel

cp build-32/asar/bin/asar "$ARTIFACT_DIR/asar-32"
cp -L build-32/asar/lib/libasar.so "$ARTIFACT_DIR/libasar-32.so"

# 64-bit build
cmake -B build-64 -S . \
    -DASAR_GEN_EXE=ON \
    -DASAR_GEN_DLL=ON \
    -DASAR_GEN_LIB=OFF

cmake --build build-64 --target asar-standalone asar --parallel

cp build-64/asar/bin/asar "$ARTIFACT_DIR/asar-64"
cp -L build-64/asar/lib/libasar.so "$ARTIFACT_DIR/libasar-64.so"

echo "ASAR build done."
