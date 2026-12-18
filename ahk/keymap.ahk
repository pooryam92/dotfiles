; Windows keymap — counterpart of keyd/default.conf (plus FancyZones layout hotkeys).
;
;   CapsLock          tap = Esc, hold = Ctrl (composes with tapped one-shots)
;   Esc               toggles CapsLock
;   LAlt / Shift / LCtrl  tap = composable one-shot (1000 ms), hold = normal modifier
;   Win+r / Win+Shift+r   FancyZones spotlight / two-up layout (when FancyZones is running)
;
; Started elevated at logon by ahk/install.ps1. Reload from the tray icon
; after editing. See ahk/README.md.
#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook True
SendMode "Input"
A_MenuMaskKey := "vkE8"
A_IconTip := "Keymap (CapsLock + one-shot mods)"

ONESHOT_TIMEOUT_MS := 1000
TAP_MAX_MS := 300

; Virtual one-shot state: no modifier is physically held while armed, so a crash,
; UAC prompt, or timeout can never leave Ctrl/Alt/Shift stuck down.
armed  := Map()
downAt := Map()
used   := Map()

; Only runs while at least one one-shot modifier is armed. Captures the next
; non-modifier key and re-emits it with the armed modifiers + any held keys ({Blind}).
ih := InputHook("L0")
ih.KeyOpt("{All}", "NS")
ih.KeyOpt("{LControl}{RControl}{LShift}{RShift}{LAlt}{RAlt}{LWin}{RWin}{CapsLock}{Escape}", "-NS")
ih.OnKeyDown := OnArmedKeyDown

; --- CapsLock = tap Esc / hold Ctrl; Esc = CapsLock --------------------------

*CapsLock:: {
    if downAt.Has("CapsLock")
        return
    downAt["CapsLock"] := A_TickCount
    used["CapsLock"] := false
    Send("{Blind}{LCtrl down}")
}

*CapsLock up:: {
    wasTap := downAt.Has("CapsLock")
        && !used.Get("CapsLock", true)
        && A_PriorKey = "CapsLock"
        && (A_TickCount - downAt["CapsLock"] < TAP_MAX_MS)
    downAt.Delete("CapsLock")
    used.Delete("CapsLock")
    Send("{Blind}{LCtrl up}")
    if wasTap {
        MarkHeldUsed()
        prefix := ConsumeArmed()
        Send("{Blind}" . prefix . "{Escape}")
    }
}

*Escape:: {
    MarkHeldUsed()
    ClearArmed()
    SetCapsLockState !GetKeyState("CapsLock", "T")
}

; --- Composable one-shot modifiers -------------------------------------------

*LAlt::OnModDown("LAlt", "LAlt")
*LAlt up::OnModUp("LAlt", "Alt", "LAlt", true)

*LShift::OnModDown("LShift", "LShift")
*LShift up::OnModUp("LShift", "Shift", "LShift")

*RShift::OnModDown("RShift", "RShift")
*RShift up::OnModUp("RShift", "Shift", "RShift")

*LCtrl::OnModDown("LCtrl", "LCtrl")
*LCtrl up::OnModUp("LCtrl", "Ctrl", "LCtrl")

; Mouse actions count as using any held modifier (Ctrl+click, Shift+click, Alt+drag)
; so releasing the modifier afterwards doesn't fire Esc or arm a stray one-shot.
~*LButton::
~*RButton::
~*MButton::
~*WheelUp::
~*WheelDown:: {
    MarkHeldUsed()
    ClearArmed()
}

; --- FancyZones layout hotkeys (replaces PowerToys Keyboard Manager) ---------

#HotIf ProcessExist("PowerToys.FancyZones.exe")
#r:: {
    MarkHeldUsed()
    twoUp := armed.Has("Shift")
    ClearArmed()
    Send(twoUp ? "#^!2" : "#^!1")
}

#+r:: {
    MarkHeldUsed()
    ClearArmed()
    Send("#^!2")
}
#HotIf

; --- Helpers -----------------------------------------------------------------

OnModDown(physKey, sendKey) {
    if downAt.Has(physKey)
        return
    downAt[physKey] := A_TickCount
    used[physKey] := false
    Send("{Blind}{" . sendKey . " down}")
}

OnModUp(physKey, modName, sendKey, maskMenu := false) {
    untouched := downAt.Has(physKey) && !used.Get(physKey, true) && A_PriorKey = physKey
    wasTap := untouched && (A_TickCount - downAt[physKey] < TAP_MAX_MS)
    downAt.Delete(physKey)
    used.Delete(physKey)

    ; Sending vkE8 before LAlt up prevents Windows from focusing the active window's
    ; menu bar when Alt is tapped (or held and released without pressing another key).
    if maskMenu && untouched
        Send("{Blind}{vkE8}{" . sendKey . " up}")
    else
        Send("{Blind}{" . sendKey . " up}")

    if wasTap
        ToggleArmed(modName)
}

ToggleArmed(modName) {
    if armed.Has(modName) {
        armed.Delete(modName)
        if armed.Count = 0 {
            ClearArmed()
            return
        }
    } else {
        armed[modName] := true
    }
    if !ih.InProgress
        ih.Start()
    SetTimer(ClearArmed, -ONESHOT_TIMEOUT_MS)
}

OnArmedKeyDown(hook, vk, sc) {
    prefix := ConsumeArmed()
    MarkHeldUsed()
    Send("{Blind}" . prefix . "{vk" . Format("{:x}", vk) . "sc" . Format("{:x}", sc) . "}")
}

ConsumeArmed() {
    prefix := (armed.Has("Ctrl")  ? "^" : "")
            . (armed.Has("Alt")   ? "!" : "")
            . (armed.Has("Shift") ? "+" : "")
    ClearArmed()
    return prefix
}

ClearArmed() {
    SetTimer(ClearArmed, 0)
    armed.Clear()
    if ih.InProgress
        ih.Stop()
}

MarkHeldUsed() {
    for k in downAt
        used[k] := true
}
