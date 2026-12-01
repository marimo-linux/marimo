-- キー操作(SuperはWindowsキー)

local mainMod     = "SUPER"
local terminal    = "kitty"
local fileManager = "thunar"
local browser     = "firefox"

-- Noctaliaに命令を送る(コマンド一覧は`noctalia msg --help`)
local function noctalia(args) return hl.dsp.exec_cmd("noctalia msg " .. args) end

-- アプリ
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))

-- Noctalia
hl.bind(mainMod .. " + R", noctalia("panel-toggle launcher"))
hl.bind(mainMod .. " + L", noctalia("session lock"))
hl.bind(mainMod .. " + N", noctalia("panel-toggle notification-history"))
hl.bind(mainMod .. " + A", noctalia("panel-toggle control-center"))
hl.bind(mainMod .. " + I", noctalia("settings-open"))
hl.bind(mainMod .. " + ESCAPE", noctalia("panel-toggle session"))
hl.bind(mainMod .. " + SHIFT + V", noctalia("panel-toggle clipboard"))
hl.bind(mainMod .. " + TAB", noctalia("window-switcher"))

-- ウィンドウ
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- ワークスペース: Super+数字で切り替え、Super+Shift+数字でウィンドウを移動
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Super+左ドラッグで移動、Super+右ドラッグでサイズ変更
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- スクリーンショット: Printは画面全体、Shift+Printは範囲を選ぶ
hl.bind("Print", noctalia("screenshot-fullscreen"))
hl.bind("SHIFT + Print", noctalia("screenshot-region"))

-- 音量・明るさ・メディアキー
hl.bind("XF86AudioRaiseVolume", noctalia("volume-up"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", noctalia("volume-down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        noctalia("volume-mute"), { locked = true })
hl.bind("XF86AudioMicMute",     noctalia("mic-mute"),    { locked = true })
hl.bind("XF86MonBrightnessUp",  noctalia("brightness-up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",noctalia("brightness-down"), { locked = true, repeating = true })
hl.bind("XF86AudioNext",  noctalia("media next"),     { locked = true })
hl.bind("XF86AudioPause", noctalia("media toggle"),   { locked = true })
hl.bind("XF86AudioPlay",  noctalia("media toggle"),   { locked = true })
hl.bind("XF86AudioPrev",  noctalia("media previous"), { locked = true })
