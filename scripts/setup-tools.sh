#!/usr/bin/env bash
set -euo pipefail
mkdir -p tools && cd tools

# jadx: dịch dex -> Java + xuất Gradle project
gh release download -R skylot/jadx -p 'jadx-[0-9]*.zip' --clobber
unzip -qo jadx-*.zip -d jadx
chmod +x jadx/bin/jadx

# apktool: giải mã resource + smali chính xác
gh release download -R iBotPeaches/apktool -p 'apktool_*.jar' --clobber
mv apktool_*.jar apktool.jar

jadx/bin/jadx --version
java -jar apktool.jar --version
