-- モニターの設定
-- モニター名は`hyprctl monitors`で確認できる(例: DP-1、HDMI-A-1、eDP-1)

-- 既定: すべてのモニターを推奨の解像度で自動配置する
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- 例: DP-1を1920x1080 144Hzにして左に、HDMI-A-1をその右に並べる
-- hl.monitor({ output = "DP-1",     mode = "1920x1080@144", position = "0x0",    scale = 1 })
-- hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60",  position = "1920x0", scale = 1 })

-- 例: 4Kモニターを拡大率1.5で使う
-- hl.monitor({ output = "DP-1", mode = "3840x2160@60", position = "0x0", scale = 1.5 })

-- 例: モニターを使わない
-- hl.monitor({ output = "HDMI-A-1", disabled = true })
