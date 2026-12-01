-- キーボード・マウス・タッチパッド

hl.config({
    input = {
        kb_layout = "jp",
        kb_model  = "jp106",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
        },
    },
})

-- 3本指で左右にスワイプしてワークスペースを切り替える
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- 例: 英語キーボードを使う
-- hl.config({ input = { kb_layout = "us", kb_model = "" } })

-- 例: 特定のマウスだけ感度を変える(名前は`hyprctl devices`で確認できる)
-- hl.device({ name = "logitech-gaming-mouse", sensitivity = -0.5 })
