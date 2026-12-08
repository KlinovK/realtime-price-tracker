#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
tool_dir="$(mktemp -d)"
trap 'rm -rf "$tool_dir"' EXIT

curl --fail --location --silent --show-error \
  https://github.com/realm/SwiftLint/releases/download/0.65.1/portable_swiftlint.zip \
  --output "$tool_dir/swiftlint.zip"
printf '%s  %s\n' c1e429b0599cf1b516f369a2d9ec04eaf0e436f3c12b637df8851fa52ff694d0 "$tool_dir/swiftlint.zip" | shasum -a 256 --check --status
unzip -oq "$tool_dir/swiftlint.zip" -d "$tool_dir/swiftlint"

curl --fail --location --silent --show-error \
  https://github.com/nicklockwood/SwiftFormat/releases/download/0.64.7/swiftformat.zip \
  --output "$tool_dir/swiftformat.zip"
printf '%s  %s\n' e82e224325cbd3403fc7b68caf6c917926dc106de3af875fca4b87e3c4634038 "$tool_dir/swiftformat.zip" | shasum -a 256 --check --status
unzip -oq "$tool_dir/swiftformat.zip" -d "$tool_dir/swiftformat"

[[ "$("$tool_dir/swiftlint/swiftlint" version)" == 0.65.1 ]]
[[ "$("$tool_dir/swiftformat/swiftformat" --version)" == 0.64.7 ]]
cd "$repo_root"
sources=(experiments/sp-03-atomic-persistence/Sources experiments/sp-03-atomic-persistence/Tests)
"$tool_dir/swiftlint/swiftlint" lint --config .swiftlint.yml --no-cache --strict "${sources[@]}"
"$tool_dir/swiftformat/swiftformat" "${sources[@]}" --config .swiftformat --cache ignore --lint
