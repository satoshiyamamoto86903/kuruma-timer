#!/bin/bash
# Gradleを使わずにAPKをビルドする
set -e
cd "$(dirname "$0")"
SDK=${ANDROID_HOME:-$HOME/android-sdk}
BT=$SDK/build-tools/35.0.0
JAR=$SDK/platforms/android-35/android.jar
rm -rf out && mkdir -p out/res out/classes out/dex assets
# 署名鍵のパスワードはGitに入れない別ファイル（keystore.pass）に置く
[ -f keystore.pass ] || { head -c 18 /dev/urandom | base64 | tr -d '/+=' > keystore.pass; chmod 600 keystore.pass; }
PASS=$(cat keystore.pass)
# アプリ用HTML（外部フォントを外してオフラインで動くようにする）
sed -e '/fonts.googleapis.com/d' -e '/fonts.gstatic.com/d' ../index.html > assets/index.html
$BT/aapt2 compile --dir res -o out/res
$BT/aapt2 link -I $JAR --manifest AndroidManifest.xml -A assets -o out/base.apk out/res/*.flat --java out/gen
javac -source 11 -target 11 -classpath $JAR -d out/classes $(find src out/gen -name '*.java') 2>&1 | grep -v warning || true
$BT/d8 --lib $JAR --min-api 24 --output out/dex $(find out/classes -name '*.class')
cp out/base.apk out/unsigned.apk
(cd out/dex && zip -q ../unsigned.apk classes.dex)
$BT/zipalign -f 4 out/unsigned.apk out/aligned.apk
[ -f kuruma.keystore ] || keytool -genkeypair -keystore kuruma.keystore -alias kuruma -keyalg RSA -keysize 2048 -validity 10000 -storepass "$PASS" -keypass "$PASS" -dname "CN=Kuruma Timer"
$BT/apksigner sign --ks kuruma.keystore --ks-pass "pass:$PASS" --out ../kuruma-timer.apk out/aligned.apk
echo "OK: $(cd .. && pwd)/kuruma-timer.apk"
