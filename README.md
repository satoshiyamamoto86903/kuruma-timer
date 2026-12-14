# くるまタイマー

子ども向けのカウントダウンタイマーです。分数を決めてスタートすると、車がくねくね道を走ってゴールの旗に向かいます。数字が読めなくても、車の位置で残り時間がわかります。

- 残りの道の線が、時間に合わせて緑→黄→赤に変わる
- ゴールに着くと音と振動で知らせる
- 長押しで解除するロック付き（ロック中は戻るボタンでも閉じない）
- アプリを開いている間は画面が消えない
- ネット接続なしで動く

## インストール

[Releases](../../releases) から `kuruma-timer-*.apk` をスマホにダウンロードしてインストールします。「提供元不明のアプリ」の確認が出たら許可してください。Android 7.0 以降で動きます。

## しくみ

画面はすべて `index.html`（HTML・SVG・JavaScript）で、Androidアプリはそれを WebView で表示するだけの小さなラッパーです。ブラウザで `index.html` を開けば、そのまま動きを確認できます。

```
index.html                 タイマー本体
android/
  AndroidManifest.xml
  src/.../MainActivity.java  WebViewで index.html を表示
  res/                     アプリ名・アイコン
  build.sh                 APKのビルドスクリプト
```

## ビルド

Gradle を使わず、Android SDK のツール（aapt2 / javac / d8 / zipalign / apksigner）を直接呼んでビルドします。メモリの少ないPCでも数秒で終わります。

必要なもの：

- JDK 17 以降
- Android SDK の `build-tools;35.0.0` と `platforms;android-35`（`ANDROID_HOME` で場所を指定。省略時は `~/android-sdk`）

```sh
./android/build.sh
```

`kuruma-timer.apk` ができます。初回は署名用の鍵 `android/kuruma.keystore` とパスワード `android/keystore.pass` が自動で作られます。どちらも `.gitignore` 済みです。同じ鍵で署名しないと上書きアップデートできないので、大切に保管してください。

アップデートを出すときは、`AndroidManifest.xml` の `versionCode` を上げてからビルドします。

## ライセンス

MIT
