# NANACA†CRASH!! — オリジナル版の移植

<p align="center">
  <img src="nanaca-crash.webp" alt="NANACA†CRASH!!">
</p>

[English](README.md) · [Français](README.fr.md) · 日本語 · [简体中文](README.zh-CN.md)

オリジナル版『**NANACA†CRASH!!**』の、非公式の Windows / Linux 移植です。逆コンパイルしたコードをもとに Rust で書かれています：**Flash 1.10** 版と **Android 1.2.0** 版の二本です。バグも含めて、オリジナルとまったく同じ遊び心地を目指しています。

> [!IMPORTANT]
> このリポジトリとそのリリースには、**著作権のあるファイルは一切含まれていません**：ゲームの素材も、オリジナルのコードもありません。オリジナルのゲームをご自身で用意する必要があります：画面に表示されるものも音も、すべてそこから読み込まれます。

それぞれの移植版は、実行ファイルの隣に置かれたオリジナルのゲームファイルを読み込み、起動前に CRC32 で確認します。ファイルは別の場所に置くこともできます：セーブファイルの `"assets"` → `"path"` にそのパス（またはそれを含むフォルダ）を指定してください。相対パスは実行ファイルの場所が基準です。一度確認したあとは、サイズと日付でファイルを判別します（`"assets"` → `"checked"`）。

セーブファイルは、Windows では `Documents\My Games`（Windows が認識しているドキュメントフォルダ。移動や同期をしていても可）、Linux では `~/.local/share` に保存されます。実行ファイルの隣に `portable.txt` を置くと、代わりに実行ファイルの隣の `saves` フォルダに保存されます。

## Flash 1.10

- 必要なファイル：NANACA†CRASH!! 1.10 のオリジナルの SWF（CRC32 `53A65665`）。名前は `.swf` で終わっていれば何でもかまいません。
- `nanaca_crash_flash.exe`（Linux では `nanaca_crash_flash`）の隣に置いて、実行ファイルを起動してください。
- オリジナルと同じくマウスで遊べます（ステージは 700 × 400、30 fps）。ゲームパッドでも遊べます：十字キーまたは左スティックでボタンを選び、A でクリック（ボタンを選んでいないとき：発射ゲージと攻撃のクリック）、B で HOW TO PLAY を閉じ、Start でポーズ、Start + Select で終了します。
- Alt+Enter または F11：ボーダーレスのフルスクリーン。
- セーブファイル：Windows では `Documents\My Games\Nanaca Crash\flash_save.json`、Linux では `~/.local/share/Nanaca Crash/flash_save.json`。

## Android 1.2.0

- 必要なファイル：NANACA†CRASH!! 1.2.0 の APK（CRC32 `BCBAB1C3`）。名前は `.apk` で終わっていれば何でもかまいません。
- `nanaca_crash_android.exe`（Linux では `nanaca_crash_android`）の隣に置いて、実行ファイルを起動してください。
- タッチの代わりにマウスで、またはキーボードやゲームパッドで遊べます：十字キー、スティック、矢印キーでボタンを選び、A または Enter でタッチ（ボタンを選んでいないとき：ゲージと攻撃のタッチ）、B または Escape が Android の戻るキー、Start でポーズ、Start + Select で終了します。
- Alt+Enter または F11：ボーダーレスのフルスクリーン。
- アプリ内課金はすべて解放済みです。広告、Kamcord、Twitter、ショップ、Google Play は取り除いています。実績は、アカウントにログインしているときと同じように、セーブファイルに記録されます。
- セーブファイル：Windows では `Documents\My Games\Nanaca Crash\android_save.json`、Linux では `~/.local/share/Nanaca Crash/android_save.json`。ギャラリーの壁紙は `Pictures\Nanaca Crash Android` に保存されます。

### あえて修正していないゲームのバグ

オリジナルに忠実であるため、次のバグはそのまま残しています：

- 16:9 より縦長の画面（縦向き）では、七香が太一にぶつかるときに太一を追い越してしまいます：スタート時と空中攻撃での七香の位置は固定（左端から約 240 ポイント）ですが、太一は画面の中央にいるためです。16:9 以上の横長の画面では、普通に当たります。
- 一部のフォントの色はステージに合わせて変わりますが、変わらないものもあります。
- 最初のクラッシュの終わりに、太一が約 26 ポイント上へ瞬間移動します：クラッシュでは太一を身長の半分の高さに置き、飛行は打ち上げの高さ（0.75 m）から始まるためです。
- 背景：手前にあるのに、隠している物よりゆっくりスクロールし、遠くにあるように見える要素があります。浜辺の島は海の手前を通りますが、海の六分の一の速さでスクロールします。通学路では、神社が一番遠い森の手前を、その森より遅く通り、通行人が近くの森の手前を、その森より遅く通ります。
- 背景：最後の画像が抜けて動かなくなる列があります（夏の 8 番目の「shorefront」、花火のステージの 9 番目の「n_woods0」と 8 番目の「n_woods1」、夜の 6 番目の遠い山）。
- キャラクターのアニメーション（Cocos2d-x）：動きの最後のフレームで、見えなくなるはずのボーンが、一つ前のフレームの透明度をもう一段階保ちます（たとえば霧の「BOOST」は、0 ではなく 17 % の不透明度のまま）：色のないキーフレームの区間では、Cocos が色を更新しないためです。
- 追い越したキャラクター：レースから外れる（そして列に戻る）距離は、画面上の位置から計算されるため、画面の幅によって変わります。
- 速度の実績（100 km/h と 300 km/h）：速度は 5 フレームに 1 回しか確認されず、必殺技や滑空の間（速度が隠れているとき）も確認されません：その間の最高速度は数えられないことがあります。
- 浜辺のヤシの木：高さのずれはコード上の番号から決まります（3、−4、4、−4、4、−5、5…と、列に沿ってだんだん広がります）。列はヤシの木四本ごとに繰り返すため、繰り返すたびにヤシの木が 1 ポイント跳ねます。
- スタートと見里の必殺技：黄色いフラッシュが、光線と同時に始まらず、0.66 秒待ってから二回点滅します（使い回されたアクションの配列）。
- コンボ：コンボのたびに「COMBO」のテキストが一つ増えますが、表示も削除もされません。
- キャラクターが太一を受け止めると、太一は受け止められていたときの回転からではなく、水平の状態で飛び出します（回転を間違ったレイヤーから読んでいるため）。
- 霧と美希の必殺技のあと、速度計は冬子か見里の次の必殺技まで隠れたまま（「---.--」）になります。
- CHARGE の打ち上げ後の DOUBLE のフォースフィールド：DOUBLE の緑の光は、打ち上げのオレンジの光が置いた位置のまま、10 ポイント下に残ります（同じ画像を両方に使っていて、その位置が元に戻されないため）。
- 美希の通常攻撃：美希は記憶している勢い（最初は 70° で 11 m/s）で打ちますが、美希が締めくくる COMBO の最後でこれが COMBO の打ち上げの勢い（45° で 24 m/s）に置き換わり、レースの終わりまでそのままになります：何の表示もないまま、通常攻撃が二倍強く、低くなります。コードが同じ霧は、毎回打つ前に自分の勢い（45° で 10 m/s）を設定し直しますが、美希にはその一行がありません。

## ファイルの確認

CRC32 でファイルが正しい版かどうかがわかります。7-Zip（右クリック > CRC SHA > CRC-32）または Python で確認できます：

```
python Tools/crc32.py <ファイル>
```

## ビルド

必要なもの：[Rust](https://rustup.rs)（stable）。

### Windows

```
build.bat
```

移植版をリリースビルドし、配布用のアーカイブ（実行ファイルのみ、ゲームのファイルは含みません）を作ります：`target\Nanaca.Crash.Flash.Windows.zip`、`target\Nanaca.Crash.Android.Windows.zip`、さらに両方の実行ファイルをまとめた `target\Nanaca.Crash.All.Windows.zip`。

### Linux

`pkg-config` と ALSA のヘッダーも必要です（Ubuntu では `sudo apt install pkg-config libasound2-dev`）。Linux で：

```
./build.sh
```

Windows からは、`build_linux.bat` が WSL（Ubuntu）で同じことを行います。アーカイブは `target/` に作られます：`Nanaca.Crash.Flash.Linux.tar.gz`、`Nanaca.Crash.Android.Linux.tar.gz`、さらに両方をまとめた `Nanaca.Crash.All.Linux.tar.gz`。

## 構成

| フォルダ | 内容 |
|---|---|
| `Nanaca-Crash-Flash/` | Flash 1.10 版の移植 |
| `Nanaca-Crash-Android/` | Android 1.2.0 版の移植 |
| `Tools/` | オリジナルの調査に使ったツール：確認、APK からの取り出し、FFDec（Flash）と Ghidra（Android）による逆コンパイル（`Tools/README.md` を参照） |
| `docs/` | ゲームの調査（フランス語）：Android 版（[android.md](docs/android.md)） |
| `decompiled/` | 逆コンパイルしたオリジナルのコード。移植のための参照用（git の対象外。`Tools/Flash/decompile.bat` と `Tools/Android/decompile.bat` で作られます） |

## クレジット

NANACA†CRASH!! は『CROSS†CHANNEL』（FlyingShine / WillPlus、シナリオ：田中ロミオ）の二次創作ゲームです。ゲームデザインとオリジナルの Flash 版は Takahiro Narumiya、iOS / Android 版は WillPlus によるものです。ゲーム、キャラクター、素材に関するすべての権利は、それぞれの権利者に帰属します。これらの移植版は非公式のものであり、権利者とは一切関係ありません。

## ライセンス

Copyright (C) 2026 Nyaldee. [GNU General Public License v3.0](LICENSE) のもとで配布されています。全文は `LICENSE` ファイルを参照してください。

AnthropicのAIである[Claude](https://claude.com)が、このプロジェクトのコードに貢献しています。
