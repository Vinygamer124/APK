#!/usr/bin/env bash
# Dùng: bash scripts/join-chunks.sh [tên-thư-mục-trong-chunks]
set -euo pipefail
ONLY="${1:-}"
mkdir -p dist
found=0
for m in chunks/*/manifest.json; do
  [ -f "$m" ] || continue
  dir="$(dirname "$m")"; folder="$(basename "$dir")"
  if [ -n "$ONLY" ] && [ "$ONLY" != "$folder" ]; then continue; fi
  found=1
  name="$(basename "$(jq -r .name "$m")")"
  size="$(jq -r .size "$m")"
  sha="$(jq -r .sha256 "$m")"
  out="dist/$name"
  : > "$out"
  echo "=== $folder -> $out ==="
  while IFS= read -r part; do
    part="$(basename "$part")"
    if [ ! -f "$dir/$part" ]; then
      echo "::error::Thiếu chunk $dir/$part (đã push đủ file chưa? hãy push manifest.json sau cùng)"; exit 1
    fi
    cat "$dir/$part" >> "$out"
  done < <(jq -r '.parts[].file' "$m")

  got_size="$(stat -c %s "$out")"
  got_sha="$(sha256sum "$out" | cut -d' ' -f1)"
  [ "$got_size" = "$size" ] || { echo "::error::Sai dung lượng: $got_size != $size"; exit 1; }
  [ "$got_sha" = "$sha" ] || { echo "::error::Sai SHA-256: $got_sha != $sha"; exit 1; }
  echo "OK  $got_size bytes  sha256=$got_sha"
done
[ "$found" = 1 ] || { echo "::error::Không tìm thấy manifest.json trong chunks/"; exit 1; }
