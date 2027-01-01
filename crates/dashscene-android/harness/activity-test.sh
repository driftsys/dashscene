#!/usr/bin/env bash
# Exercise both Android activities on a JVM using fake Android and native APIs.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "${here}/../../.." && pwd)"

if ! command -v javac >/dev/null 2>&1 || ! javac -version >/dev/null 2>&1; then
    echo "activity-test: javac is required (JDK 17 or later)" >&2
    exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/files"
sources=()
while IFS= read -r -d '' source; do
    sources+=("${source}")
done < <(find "${here}/test-java" -name '*.java' -print0)

javac --release 17 -encoding UTF-8 -d "${work}/classes" \
    "${sources[@]}" \
    "${here}/java/dev/driftsys/dashscene/HarnessActivity.java" \
    "${here}/java/dev/driftsys/dashscene/DsFace.java" \
    "${root}/demo-android/android/java/dev/driftsys/dashscene/demo/DemoActivity.java"

java -Dtest.files="${work}/files" -cp "${work}/classes" ActivityTest
