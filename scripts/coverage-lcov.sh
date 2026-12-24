#!/usr/bin/env bash
# Exports the coverage of the last `swift test --enable-code-coverage` run as LCOV.
# Usage: scripts/coverage-lcov.sh [output file, default coverage.lcov]
set -euo pipefail

output="${1:-coverage.lcov}"
profdata="$(dirname "$(swift test --show-codecov-path)")/default.profdata"
bin_path="$(swift build --show-bin-path)"

# Test binaries: one per test target with the newer SwiftPM build system, or a single
# MathPrimalityPackageTests bundle with the older one. On Linux they are plain executables.
binaries=()
while IFS= read -r binary; do
    binaries+=("$binary")
done < <(find "$bin_path" -type f -perm -u+x \( -path "*.xctest/Contents/MacOS/*" -o -name "*PackageTests.xctest" \))

if [ ${#binaries[@]} -eq 0 ]; then
    echo "No test binaries found in $bin_path" >&2
    exit 1
fi

if command -v xcrun > /dev/null; then llvm_cov=(xcrun llvm-cov); else llvm_cov=(llvm-cov); fi

# Only the library's own code counts: skip the tests, the build directory and the
# Heap and PriorityQueue models adapted from the Swift Algorithm Club.
# llvm-cov takes the first binary as a positional argument and the rest with -object.
objects=("${binaries[0]}")
for binary in "${binaries[@]:1}"; do
    objects+=(-object "$binary")
done

"${llvm_cov[@]}" export -format=lcov -instr-profile "$profdata" "${objects[@]}" \
    -ignore-filename-regex='/(\.build|Tests|Sources/MathPrimality/Models)/' > "$output"

echo "Wrote $output"
