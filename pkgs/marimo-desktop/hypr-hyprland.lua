-- Marimo LinuxのHyprland設定
-- 役割ごとにファイルを分けているので、変えたいものだけ開いて編集する。
-- バー・ランチャー・通知・ロック画面・壁紙の設定はNoctalia(~/.config/noctalia/config.toml)にある。
-- 設定の書き方: https://wiki.hypr.land/configuring/

require("monitors")   -- モニター(解像度・位置・拡大率)
require("env")        -- 環境変数・日本語入力
require("autostart")  -- ログイン時に起動するもの
require("input")      -- キーボード・マウス・タッチパッド
require("appearance") -- 見た目(隙間・枠・角丸・アニメーション)
require("keybinds")   -- キー操作
require("rules")      -- ウィンドウごとのルール
