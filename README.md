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
- **KDE Plasmaデスクトップ**: Wayland、Noto CJKフォント、Firefox(日本語版)を同梱
- **グラフィカルインストーラー**: Calamaresで、ディスクの選択とユーザー作成だけでインストールできる(UEFI・BIOSの両方に対応)
- **アップデートのお知らせ**: 更新があるとデスクトップに通知が出て、ボタン1つで更新できる(メニューの「システムを更新」からも実行可能)
- **日本のミラーを優先**: パッケージは日本国内のミラーから取得し、reflectorが週1回、速い順に並べ直す
- **Flatpak対応**: Flathubが登録済みで、Discoverからアプリを探してインストールできる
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
4. 画面の案内に従って、ディスクとユーザー名・パスワードを設定します
5. 完了したら再起動し、USBメモリを抜きます

> ISOイメージの配布は準備中です。今はソースからビルドしてください。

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
