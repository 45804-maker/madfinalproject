#!/usr/bin/env bash
set -euo pipefail

flutter_version="3.47.5"
archive="flutter_linux_${flutter_version}-stable.tar.xz"
sha256="2132e990f236f8d22e7c6314b29a191a95b10d7cbcfec9b4e2e303d996652cbb"
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

curl --fail --location --retry 3 \
  "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/${archive}" \
  --output "${work_dir}/${archive}"

printf '%s  %s\n' "$sha256" "${work_dir}/${archive}" | sha256sum --check --status
tar -xJf "${work_dir}/${archive}" -C "$work_dir"
git config --global --add safe.directory "${work_dir}/flutter"

"${work_dir}/flutter/bin/flutter" config --no-analytics
"${work_dir}/flutter/bin/flutter" build web --release
