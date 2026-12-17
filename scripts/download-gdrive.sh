#!/usr/bin/env bash
# Dùng: bash scripts/download-gdrive.sh "<link hoặc ID Google Drive>" [thư-mục-đích=apk]
# Hỗ trợ: link file, ID file, hoặc link thư mục (tải mọi file .apk trong đó).
set -euo pipefail
SRC="${1:?Thiếu link/ID Google Drive}"
DEST="${2:-apk}"
mkdir -p "$DEST"

pip install -q --user gdown
export PATH="$HOME/.local/bin:$PATH"

if [[ "$SRC" == *"/folders/"* || "$SRC" == *"drive/folders"* ]]; then
  gdown --folder --remaining-ok "$SRC" -O "$DEST/_folder"
  find "$DEST/_folder" -type f -name '*.apk' -exec mv -f {} "$DEST/" \;
  rm -rf "$DEST/_folder"
elif [[ "$SRC" == http* ]]; then
  gdown --fuzzy "$SRC" -O "$DEST/"
else
  gdown "https://drive.google.com/uc?id=$SRC" -O "$DEST/"
fi

# gdown giữ tên gốc; nếu file không có đuôi .apk thì thêm vào
for f in "$DEST"/*; do
  [ -f "$f" ] || continue
  case "$f" in *.apk) ;; *) mv -f "$f" "$f.apk" ;; esac
done

echo "Đã tải:"; ls -lh "$DEST"/*.apk
# Kiểm tra đúng là APK (file zip), tránh trường hợp Drive trả về trang HTML
for f in "$DEST"/*.apk; do
  unzip -tq "$f" >/dev/null 2>&1 || { echo "::error::$f không phải APK hợp lệ (link chưa share 'Anyone with the link' hoặc bị giới hạn lượt tải?)"; exit 1; }
done
