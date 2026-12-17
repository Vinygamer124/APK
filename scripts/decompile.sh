#!/usr/bin/env bash
# Dùng: bash scripts/decompile.sh [file.apk ...]   (mặc định: mọi file trong apk/)
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
JADX="$ROOT/tools/jadx/bin/jadx"
APKTOOL="java -jar $ROOT/tools/apktool.jar"

if [ "$#" -gt 0 ]; then APKS=("$@"); else mapfile -t APKS < <(find "$ROOT/apk" -name '*.apk'); fi
[ "${#APKS[@]}" -eq 0 ] && { echo "Không có file APK nào trong apk/"; exit 1; }

for apk in "${APKS[@]}"; do
  name="$(basename "$apk" .apk)"
  out="$ROOT/output/$name"
  rm -rf "$out"; mkdir -p "$out"
  echo "=== $name ==="

  # 1) Gradle project (Java source + resources) - dễ mở bằng Android Studio
  "$JADX" --export-gradle --show-bad-code --deobf \
    -j 2 -d "$out/gradle-project" "$apk" || echo "jadx có cảnh báo/lỗi một số class"

  # 2) Resource gốc + smali + AndroidManifest (có thể build lại)
  $APKTOOL d -f "$apk" -o "$out/apktool" || echo "apktool lỗi"

  {
    echo "APK: $name.apk"
    echo "gradle-project/ : mã Java (jadx) + cấu trúc Gradle"
    echo "apktool/        : smali, res, AndroidManifest.xml (build lại: apktool b)"
    echo "Lưu ý: mã Java là suy ngược, có thể có đoạn lỗi; APK bị obfuscate sẽ tên ngắn a, b, c."
  } > "$out/REPORT.txt"
done
