; textfix - Hyper+E rewrites the selected text (English fix) in place.
; Included from komorebi.ahk. Engine: textfix.ps1 (exit 0 = Claude, 2 = local model, 1 = failed).
; Design: docs/superpowers/specs/2026-12-10-textfix-design.md

^!+#e::TextFix("fix")                 ; Hyper+e

TextFix(mode) {
    ; In terminals Ctrl+C is SIGINT (it would interrupt the running program), and paste can't replace a selection.
    if WinActive("ahk_exe wezterm-gui.exe") || WinActive("ahk_exe WindowsTerminal.exe") {
        TextFixTip("textfix: not available in terminals")
        return
    }
    target := WinExist("A")
    saved := ClipboardAll()
    A_Clipboard := ""
    Send "^c"
    if !ClipWait(1) {
        A_Clipboard := saved
        TextFixTip("textfix: nothing selected")
        return
    }
    orig := A_Clipboard
    ToolTip "textfix: fixing..."
    SplitPath A_LineFile, , &dir
    code := RunWait('pwsh -NoProfile -File "' dir '\textfix.ps1" -Mode ' mode, , "Hide")
    if (code = 1) {
        A_Clipboard := saved
        TextFixTip("textfix: Claude and local model unavailable")
        return
    }
    if !WinActive(target) {           ; focus moved during the fix: never paste into another window
        TextFixTip("textfix: window changed, fixed text is on the clipboard")
        return
    }
    Send "^v"
    Sleep 300                         ; let the target app read the clipboard before we swap it
    A_Clipboard := orig               ; original selection stays pasteable
    TextFixTip(code = 2 ? "textfix: fixed (local)" : "textfix: fixed")
}

TextFixTip(msg) {
    ToolTip msg
    SetTimer () => ToolTip(), -2000
}
