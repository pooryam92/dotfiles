; Spotlight new windows. FancyZones has no "default zone" setting, so when an app opens
; a window on a wide screen this presses Win+→ for you and FancyZones snaps it into the
; spotlight zone, the same as doing it by hand: it stacks there, Win+PgUp/PgDn cycles it,
; and appLastZone remembers it. niri does the same by default (new 80% column).
;
; A shell hook fires only when a taskbar window appears: no polling, and not every window
; event like komorebi, so it costs nothing while you work. Pause or exit from its tray
; icon. Started at login by install-powertoys.ps1. See extras/powertoys/README.md.
#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent                                     ; a message hook alone doesn't keep v2 running
A_IconTip := "Spotlight new windows"

DllCall("RegisterShellHookWindow", "Ptr", A_ScriptHwnd)
OnMessage(DllCall("RegisterWindowMessage", "Str", "SHELLHOOK"), OnShellEvent)

OnShellEvent(event, hwnd, *) {
    ; HSHELL_WINDOWCREATED. The delay lets the app finish placing itself and lets
    ; FancyZones restore an app's last zone first.
    if (event = 1)
        SetTimer(() => Spotlight(hwnd), -300)
}

Spotlight(hwnd) {
    try {
        if !ProcessExist("PowerToys.FancyZones.exe")  ; without it Win+→ is Windows Snap (right half)
            return
        if !WinActive(hwnd)                    ; opened in the background: don't steal focus
            return
        if (WinGetStyle(hwnd) & 0xC40000) != 0xC40000  ; title bar + resizable frame: skips dialogs, splashes, fullscreen
            return
        if DllCall("GetProp", "Ptr", hwnd, "Str", "FancyZones_zones", "Ptr")  ; already in a zone
            return
        if !IsWideScreen(hwnd)
            return
        if WinGetMinMax(hwnd) = 1
            WinRestore(hwnd)
        Send("#{Right}")
    }
}

; Desk monitors are 16:9 or wider; laptop panels are 16:10 (this one is 3840x2400) and
; have No layout, where Win+→ would fall through to Windows Snap.
IsWideScreen(hwnd) {
    mi := Buffer(40, 0)                        ; MONITORINFO
    NumPut("UInt", 40, mi)
    DllCall("GetMonitorInfo", "Ptr", DllCall("MonitorFromWindow", "Ptr", hwnd, "UInt", 2, "Ptr"), "Ptr", mi)
    w := NumGet(mi, 12, "Int") - NumGet(mi, 4, "Int")
    h := NumGet(mi, 16, "Int") - NumGet(mi, 8, "Int")
    return w / h >= 1.7
}
