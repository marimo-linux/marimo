-- ウィンドウごとのルール(クラス名は`hyprctl clients`で確認できる)

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- 設定画面やダイアログは浮かせて表示する
hl.window_rule({
    name  = "float-utilities",
    match = { class = "^(org.pulseaudio.pavucontrol|nm-connection-editor|org.fcitx..*)$" },
    float = true,
})

-- 例: Firefoxのピクチャーインピクチャーを浮かせて固定する
-- hl.window_rule({
--     name  = "pip",
--     match = { title = "^(ピクチャー イン ピクチャー|Picture-in-Picture)$" },
--     float = true,
--     pin   = true,
-- })
