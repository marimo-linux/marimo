#!/usr/bin/env bash
# ISOをCloudflare R2に公開する
#   使い方: ./publish-iso.sh [out/marimo-YYYY.MM.DD-x86_64.iso]   (省略時は out/ の最新)
#   設定:   ~/.config/marimo/r2.env (MARIMO_R2_ENVで変更可)
#             R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY, R2_BUCKET, ISO_BASE_URL
#   配置:   iso/<version>/{ISO, .sha256, .sig}、iso/latest/marimo-x86_64.iso{,.sha256,.sig}(固定URL)、iso/latest.json
#           古い版は KEEP 世代を超えたら削除
set -euo pipefail
cd "$(dirname "$0")"

ENV_FILE="${MARIMO_R2_ENV:-$HOME/.config/marimo/r2.env}"
KEEP="${KEEP:-2}"
MARIMO_GNUPGHOME="${MARIMO_GNUPGHOME:-$HOME/.marimo-signing/gnupg}"
SIGN_KEY="$(cut -d: -f1 pkgs/marimo-keyring/marimo-trusted)"

[ -f "$ENV_FILE" ] || { echo "$ENV_FILE がありません" >&2; exit 1; }
# shellcheck disable=SC1090
. "$ENV_FILE"
for v in R2_ACCOUNT_ID R2_ACCESS_KEY_ID R2_SECRET_ACCESS_KEY R2_BUCKET ISO_BASE_URL; do
  [ -n "${!v:-}" ] || { echo "$ENV_FILE に $v がありません" >&2; exit 1; }
done

ISO="${1:-$(ls -1t out/marimo-*-x86_64.iso 2>/dev/null | head -1)}"
[ -f "$ISO" ] || { echo "ISOが見つかりません。./build.sh を実行してください" >&2; exit 1; }
NAME="$(basename "$ISO")"
VERSION="$(sed -E 's/^marimo-(.+)-x86_64\.iso$/\1/' <<<"$NAME")"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
ln "$ISO" "$STAGE/$NAME" 2>/dev/null || cp "$ISO" "$STAGE/$NAME"

echo "==> チェックサムと署名を作成"
(cd "$STAGE" && sha256sum "$NAME" > "$NAME.sha256")
GNUPGHOME="$MARIMO_GNUPGHOME" gpg --batch --yes --quiet --local-user "$SIGN_KEY" \
  --detach-sign --no-armor -o "$STAGE/$NAME.sig" "$STAGE/$NAME"
GNUPGHOME="$MARIMO_GNUPGHOME" gpg --batch --quiet --status-fd 1 --verify "$STAGE/$NAME.sig" "$STAGE/$NAME" 2>/dev/null \
  | grep -q "VALIDSIG $SIGN_KEY" || { echo "署名の検証に失敗しました" >&2; exit 1; }

# 固定URL用: 名前を変えたコピーのチェックサム(署名は中身に対するものなのでそのまま使える)
(cd "$STAGE" && sha256sum "$NAME" | sed "s#  $NAME\$#  marimo-x86_64.iso#" > latest.sha256)

SHA256="$(cut -d' ' -f1 "$STAGE/$NAME.sha256")"
SIZE="$(stat -c %s "$ISO")"
BASE="${ISO_BASE_URL%/}/iso/$VERSION"
cat > "$STAGE/latest.json" <<EOF
{
  "version": "$VERSION",
  "iso": "$BASE/$NAME",
  "sha256": "$SHA256",
  "sig": "$BASE/$NAME.sig",
  "size": $SIZE
}
EOF

echo "==> R2 ($R2_BUCKET) にアップロード"
docker run --rm \
  -v "$STAGE":/stage:ro \
  -v marimo-pacman-cache:/var/cache/pacman/pkg \
  -e RCLONE_CONFIG_R2_TYPE=s3 \
  -e RCLONE_CONFIG_R2_PROVIDER=Cloudflare \
  -e RCLONE_CONFIG_R2_ENDPOINT="https://$R2_ACCOUNT_ID.r2.cloudflarestorage.com" \
  -e RCLONE_CONFIG_R2_ACCESS_KEY_ID="$R2_ACCESS_KEY_ID" \
  -e RCLONE_CONFIG_R2_SECRET_ACCESS_KEY="$R2_SECRET_ACCESS_KEY" \
  -e RCLONE_CONFIG_R2_NO_CHECK_BUCKET=true \
  -e B="$R2_BUCKET" -e VERSION="$VERSION" -e NAME="$NAME" -e KEEP="$KEEP" \
  archlinux:latest bash -euc '
    pacman -Sy --noconfirm --needed rclone >/dev/null
    # ISOを先に、latest.jsonを最後に置く(未完成の版を指さないように)
    rclone copyto /stage/$NAME r2:$B/iso/$VERSION/$NAME \
      --header-upload "Content-Type: application/x-iso9660-image" --s3-chunk-size 64M --stats 30s --stats-one-line --stats-log-level NOTICE
    rclone copy /stage r2:$B/iso/$VERSION --include "$NAME.sha256" --include "$NAME.sig"
    # 固定URL(iso/latest/)はR2内でコピーして更新する
    rclone copyto r2:$B/iso/$VERSION/$NAME r2:$B/iso/latest/marimo-x86_64.iso
    rclone copyto /stage/$NAME.sig r2:$B/iso/latest/marimo-x86_64.iso.sig
    rclone copyto /stage/latest.sha256 r2:$B/iso/latest/marimo-x86_64.iso.sha256
    rclone copyto /stage/latest.json r2:$B/iso/latest.json \
      --header-upload "Content-Type: application/json" --header-upload "Cache-Control: max-age=300"

    echo "==> 古い版を削除(最新 $KEEP 世代を残す)"
    rclone lsf --dirs-only r2:$B/iso/ | sed "s#/\$##" | grep -E "^[0-9]" | sort -r | tail -n +$((KEEP + 1)) | while read -r old; do
      echo "削除: iso/$old"
      rclone purge "r2:$B/iso/$old"
    done
  '

echo
echo "公開しました: $BASE/$NAME"
echo "  固定URL: ${ISO_BASE_URL%/}/iso/latest/marimo-x86_64.iso"
echo "  SHA256: $SHA256"
