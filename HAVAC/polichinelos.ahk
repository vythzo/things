#Requires AutoHotkey v2.0

active := false
delay := 150
key := "q"

F6:: {
    global active, delay, key
    active := !active
    key := "q"
    SetTimer(Polichinelos, active ? delay : 0)
    ShowStatus()
}

F7::Adjust(-10)
F8::Adjust(10)

Adjust(amount) {
    global delay, active
    delay := Max(30, Min(2000, delay + amount))
    if active
        SetTimer(Polichinelos, delay)
    ShowStatus()
}

Polichinelos() {
    global key
    if !WinActive("ahk_exe RobloxPlayerBeta.exe")
        return
    SendEvent(key)
    key := key = "q" ? "e" : "q"
}

ShowStatus() {
    global active, delay
    ToolTip("Auto Polichinelos: " (active ? "ON" : "OFF")
        "`nIntervalo: " delay " ms")
    SetTimer(() => ToolTip(), -1500)
}
