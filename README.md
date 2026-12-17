# APK Decompiler (GitHub Actions)

Dịch ngược file APK về project bằng **jadx** (Java + Gradle project) và **apktool** (smali + resource).

## Cách dùng
**Cách 1:** đưa file `.apk` vào thư mục `apk/` rồi push → workflow tự chạy.

**Cách 2 (khuyên dùng cho APK >100MB):** upload APK lên Google Drive, chia sẻ **Anyone with the link**, rồi vào **Actions → Decompile APK → Run workflow** và dán link/ID file (hoặc link thư mục) vào ô `gdrive`. Workflow tự tải bằng `gdown` và decompile luôn, không cần push APK lên repo.

Ô `apk_url` dùng cho link tải trực tiếp khác. Tuỳ chọn tick commit kết quả vào nhánh `decompiled`.

Kết quả tải ở mục **Artifacts → decompiled-projects**:
- `<tên>/gradle-project`: mở bằng Android Studio
- `<tên>/apktool`: smali + res, sửa rồi build lại `java -jar apktool.jar b`

## Chạy local
```bash
bash scripts/setup-tools.sh   # cần gh CLI + Java 17
bash scripts/decompile.sh apk/app.apk
```

## Lưu ý
Chỉ dùng cho APK của bạn, hoặc khi được phép (khôi phục source, kiểm tra bảo mật). Code sau decompile thường cần sửa tay mới build được; app bị obfuscate/ProGuard sẽ mất tên gốc.

---

## APK quá nặng (>100MB): tách chunk và ghép lại bằng GitHub Actions

GitHub chặn file >100MB khi push, nên APK lớn được tách thành nhiều phần nhỏ.

1. Mở `chunk-splitter.html` (công cụ riêng, không nằm trong project) bằng trình duyệt, chọn APK, chọn dung lượng mỗi chunk (mặc định 50MB), bấm **Tạo chunk**.
2. Tải **ZIP** và giải nén. Sẽ có thư mục `<tên>/` gồm `manifest.json` và các `*.partNNN`.
3. Chép nguyên thư mục đó vào `chunks/` của repo rồi push (CodeBox hoặc git).
   - Nếu push nhiều lần: push các file `.part` trước, **`manifest.json` sau cùng**. Workflow chạy khi `manifest.json` thay đổi.
4. Workflow **Join APK chunks** tự ghép, kiểm tra SHA-256 và dung lượng, rồi:
   - upload artifact `joined-apk`
   - tạo **Release** chứa APK đầy đủ (giới hạn 2GB/file).

Chạy tay: Actions, Join APK chunks, Run workflow (có thể chỉ định tên thư mục). File sau khi ghép giống hệt bản gốc nên chữ ký APK không đổi.
Local: `bash scripts/join-chunks.sh` (cần `jq`).
