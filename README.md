<p align="center">
  <img src="branding/marimo-logo.svg" width="160" alt="Marimo Linux">
</p>

<h1 align="center">Marimo Linux</h1>

<p align="center">はじめやすい、日本語ですぐ使えるArch Linuxベースのディストリビューション</p>

---

Marimo Linuxは、Arch Linuxをベースに「インストールしてすぐ日本語で使える」ことを目指したディストリビューションです。

![インストーラー](docs/images/installer.png)

## 特徴

- **最初から日本語**: 表示言語・ロケール(ja_JP.UTF-8)・タイムゾーン(Asia/Tokyo)・日本語キーボード(jp106)が設定済み
- **日本語入力をプリインストール**: fcitx5 + Mozcで、インストール直後から日本語を入力できる
- **デスクトップを選べる**: インストール時にKDE Plasma(既定)・GNOME・Hyprlandから選べる。どれもWaylandで動き、Noto CJKフォントとFirefox(日本語版)が入る。KDE Plasma以外はインストール時にインターネット接続が必要
- **グラフィカルインストーラー**: Calamaresで、ディスクの選択とユーザー作成だけでインストールできる(UEFI・BIOSの両方に対応)
- **アップデートのお知らせ**: 更新があるとデスクトップに通知が出て、ボタン1つで更新できる(メニューの「システムを更新」からも実行可能)
- **日本のミラーを優先**: パッケージは日本国内のミラーから取得し、reflectorが週1回、速い順に並べ直す
- **NVIDIA対応**: RTX 20/GTX 16シリーズ以降のGPUでは、ライブ環境もインストール後もNVIDIAのオープンカーネルモジュール版ドライバー(`nvidia-open`)で動作する。それ以前のGPUはnouveauを使う
- **動画のハードウェアデコード(VA-API)**: Intel・AMD・NVIDIAのドライバーを同梱し、Firefoxなどで動画再生時のCPU負荷と消費電力を抑える。コーデック(ffmpeg・GStreamer)も入っている
- **普段使いの設定**: zram(圧縮メモリ上のスワップ)、電源プロファイル切り替え、印刷(CUPS・PDF出力)、NTFSの読み書き、SSDのTRIM、パッケージキャッシュの自動掃除を設定済み
- **Flatpak対応**: Flathubが登録済みで、Discover(KDE Plasma)やソフトウェア(GNOME)からアプリを探してインストールできる
- **素のArch Linux**: パッケージはArch公式リポジトリをそのまま使うので、Archの資料やパッケージがそのまま使える

## 動作環境

| 項目 | 必要なもの |
|---|---|
| CPU | x86_64 |
| メモリ | 2GB以上(4GB以上推奨) |
| ストレージ | 20GB以上 |
| 起動方式 | UEFIまたはBIOS(Secure Bootは未対応のため無効にしてください) |

## インストール

1. ISOイメージをUSBメモリに書き込みます(Rufus、balenaEtcher、`dd` など)
2. USBメモリから起動すると、ライブ環境のデスクトップが自動で開きます
3. デスクトップの「Marimo Linuxをインストール」をダブルクリックします
4. 画面の案内に従って、デスクトップ・ディスク・ユーザー名とパスワードを設定します
5. 完了したら再起動し、USBメモリを抜きます

### ダウンロード

最新版の情報: https://dl.marimo.minittu.net/iso/latest.json

| ファイル | URL |
|---|---|
| ISOイメージ | https://dl.marimo.minittu.net/iso/latest/marimo-x86_64.iso |
| SHA256チェックサム | https://dl.marimo.minittu.net/iso/latest/marimo-x86_64.iso.sha256 |
| GPG署名 | https://dl.marimo.minittu.net/iso/latest/marimo-x86_64.iso.sig |

上のURLは常に最新版を指します。版を指定したい場合は `latest.json` のURLを参照してください(直近の2版が残っています)。

ダウンロードしたISOは、書き込む前に確認してください。

```sh
sha256sum -c marimo-x86_64.iso.sha256
curl -fsSLO https://raw.githubusercontent.com/marimo-linux/marimo/master/pkgs/marimo-keyring/marimo.gpg
gpg --import marimo.gpg
gpg --verify marimo-x86_64.iso.sig marimo-x86_64.iso
```

署名鍵のフィンガープリントは `424A 3E2C 5973 4814 0377  2CF5 3C84 6F23 94D0 93C1` です。

## ソースからビルドする

DockerがあればArch Linux以外(WSL2など)でもビルドできます。ビルドはすべてDockerコンテナ内で行います。

```sh
# 1. [marimo] リポジトリのパッケージをビルドして署名する
./build-repo.sh

# 2. ISOイメージをビルドする(out/marimo-YYYY.MM.DD-x86_64.iso)
./build.sh
```

`build-repo.sh` はパッケージに署名するため、署名鍵の秘密鍵が `~/.marimo-signing/gnupg`(または `$MARIMO_GNUPGHOME`)に必要です。自分用にビルドする場合は、独自の鍵を作って `pkgs/marimo-keyring/` の公開鍵と `marimo-trusted` を差し替えてください。

### 動作確認

```sh
qemu-system-x86_64 -enable-kvm -m 4096 -smp 4 \
  -cdrom out/marimo-*.iso -boot d
```

## [marimo] リポジトリ

Marimo独自のパッケージは、署名付きのpacmanリポジトリとしてGitHub Releasesで配布しています。インストール済みのシステムには最初から登録されています。

```ini
[marimo]
SigLevel = Required
Server = https://github.com/marimo-linux/marimo/releases/download/repo-$arch
```

| パッケージ | 内容 |
|---|---|
| `marimo-release` | os-release、ロゴ、初回ログイン時の設定 |
| `marimo-keyring` | リポジトリ署名用の公開鍵 |
| `marimo-update-notifier` | アップデートの通知と「システムを更新」 |
| `calamares` | インストーラー(ライブ環境のみ。インストール後は削除される) |
| `ckbcomp` | Calamaresが使うキーボード設定ツール |

署名鍵のフィンガープリント: `424A 3E2C 5973 4814 0377  2CF5 3C84 6F23 94D0 93C1`

パッケージを更新して公開する手順:

```sh
./build-repo.sh marimo-release   # ビルドと署名
./publish-repo.sh                # 署名を検証してからReleasesに反映
```

ISOの公開(Cloudflare R2):

```sh
./build.sh
./publish-iso.sh   # 署名・チェックサムを付けてR2に置き、latest.jsonを更新(最新2世代と固定URLを保持)
```

`publish-iso.sh` は `~/.config/marimo/r2.env` の `R2_ACCOUNT_ID`・`R2_ACCESS_KEY_ID`・`R2_SECRET_ACCESS_KEY`・`R2_BUCKET`・`ISO_BASE_URL` を使います。

## ディレクトリ構成

```
branding/   ロゴと起動画面の元データ
pkgs/       [marimo] リポジトリのPKGBUILD
profile/    archisoプロファイル(releng をベースに改変)
  airootfs/etc/calamares/   インストーラーの設定
```

## ライセンス

Marimo Linux独自のファイルは[MITライセンス](LICENSE)です。

ただし次のものはそれぞれのライセンスに従います。

- `profile/` のうちarchiso(releng プロファイル)由来のファイル: GPL-3.0-or-later
- `pkgs/calamares`・`pkgs/ckbcomp` のPKGBUILD: AURのパッケージを元にしたもの(0BSD)
- 配布されるパッケージ本体: 各ソフトウェアのライセンス
