# Ghostty

```conf
keybind = cmd+enter=unbind
keybind = ctrl+d=unbind

# Image paste: pass Cmd+V to the app when the clipboard has no text.
# Ghostty's own paste is text-only, so OpenCode never sees an image otherwise.
# NO-OP on 1.3.1 macOS: the pasteboard check is async, so this is always
# "performable" (ghostty#11444). Kept for a future Ghostty release.
keybind = performable:super+v=paste_from_clipboard

# 设置主英文字体
font-family = "FiraCode Nerd Font Mono"

# 设置中文字体/回退字体（以苹方或更纱黑体为例）
font-family = "Sarasa Gothic SC"

# 显式固定字体大小（避免不同DPI屏幕自动换算产生差异）
font-size = 12

theme = Everforest Dark Hard
background = 293035
```