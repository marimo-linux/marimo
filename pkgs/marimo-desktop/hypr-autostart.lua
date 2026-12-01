-- ログイン時に起動するもの

hl.on("hyprland.start", function ()
    -- 更新通知などのsystemdユーザーサービスから画面を使えるようにする
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")

    -- バー・ランチャー・通知・ロック画面・壁紙
    hl.exec_cmd("noctalia")
    hl.exec_cmd("marimo-hyprland-setup")

    hl.exec_cmd("fcitx5 -d --replace")

    -- 例: ログイン時にFirefoxを開く
    -- hl.exec_cmd("firefox")
end)
