#Requires AutoHotkey v2.0
#SingleInstance Force
; ============================================================
; FKeyStudio 功能鍵工作室 原型 v0.2.1
; ============================================================
; 使用說明：
;   - 第一次執行會開啟設定畫面，之後常駐系統匣，雙擊圖示開設定。
;   - CapsLock 可分別設定單按／雙擊／長按的動作；
;     F1–F12、滑鼠中鍵與側鍵可設定單按動作。
;   - 設定存在同目錄 FKeyStudio.ini，套用後即時生效。
;   - Ctrl+Alt+P 暫停／啟用全部置換。
;   - 注意：雙擊有設定動作時，單按要等確認不是雙擊才觸發，
;     會有約 0.3 秒延遲；雙擊設「維持原功能／無作用」則單按立即觸發。
; ============================================================

; ---------- 動作庫 ----------
ActionNames := ["維持原功能", "無作用（停用）", "中英切換", "大小寫鎖定"
    , "全選", "複製", "貼上", "剪下", "復原", "重做", "儲存", "尋找"
    , "取代", "列印", "右鍵選單", "Esc", "Enter", "Backspace", "Delete"
    , "Tab", "顯示桌面", "截圖", "鎖定電腦"]
TapNames := ActionNames  ; Caps 單按／雙擊與其他鍵同一份清單
HoldNames := ["維持原功能", "無作用（停用）", "按住當 Ctrl", "按住當 Shift"
    , "按住當 Alt", "按住當 Win"]
for i, name in ActionNames
    if (i > 2)
        HoldNames.Push(name)

KeyList := ["F1","F2","F3","F4","F5","F6","F7","F8","F9","F10","F11","F12"
    , "MButton", "XButton1", "XButton2"]
KeyLabels := Map("MButton", "滑鼠中鍵", "XButton1", "滑鼠側鍵1", "XButton2", "滑鼠側鍵2")

IniFile := A_ScriptDir "\FKeyStudio.ini"
OldIniFile := A_ScriptDir "\KeyRemap.ini"  ; 舊名設定檔，首次執行自動搬移
cfg := Map()
Paused := false
settingsGui := ""
guiCtrls := Map()
pendingTap := false

; ---------- 預設值（作者預設） ----------
DefaultCfg() {
    d := Map()
    d["CapsTap"] := "中英切換"
    d["CapsDouble"] := "大小寫鎖定"
    d["CapsHold"] := "按住當 Ctrl"
    d["DoubleMs"] := 300
    d["HoldMs"] := 250
    defaults := Map("F1","全選","F2","複製","F3","貼上","F4","尋找"
        ,"F6","儲存","F7","剪下","F8","右鍵選單","MButton","右鍵選單")
    for key in KeyList
        d[key] := defaults.Has(key) ? defaults[key] : "維持原功能"
    return d
}

ValidName(name, list, fallback) {
    for item in list
        if (item = name)
            return name
    return fallback
}

LoadCfg() {
    global cfg, IniFile, KeyList, TapNames, HoldNames, ActionNames
    d := DefaultCfg()
    cfg := Map()
    legacyEnabled := Integer(IniRead(IniFile, "CapsLock", "Enabled", 1))
    cfg["CapsTap"] := ValidName(IniRead(IniFile, "CapsLock", "Tap", d["CapsTap"]), TapNames, d["CapsTap"])
    cfg["CapsDouble"] := ValidName(IniRead(IniFile, "CapsLock", "Double", d["CapsDouble"]), TapNames, d["CapsDouble"])
    cfg["CapsHold"] := ValidName(IniRead(IniFile, "CapsLock", "Hold", d["CapsHold"]), HoldNames, d["CapsHold"])
    cfg["DoubleMs"] := Integer(IniRead(IniFile, "Timing", "DoubleMs", d["DoubleMs"]))
    cfg["HoldMs"] := Integer(IniRead(IniFile, "Timing", "HoldMs", d["HoldMs"]))
    for key in KeyList
        cfg[key] := ValidName(IniRead(IniFile, "Keys", key, d[key]), ActionNames, d[key])
    if (!legacyEnabled) {  ; 舊版取消勾選＝Caps 全部還原
        cfg["CapsTap"] := "維持原功能"
        cfg["CapsDouble"] := "維持原功能"
        cfg["CapsHold"] := "維持原功能"
    }
}

SaveCfg() {
    global cfg, IniFile, KeyList
    IniDelete(IniFile, "CapsLock", "Enabled")  ; 舊版勾選欄位，清除避免重複遷移
    IniWrite(cfg["CapsTap"], IniFile, "CapsLock", "Tap")
    IniWrite(cfg["CapsDouble"], IniFile, "CapsLock", "Double")
    IniWrite(cfg["CapsHold"], IniFile, "CapsLock", "Hold")
    IniWrite(cfg["DoubleMs"], IniFile, "Timing", "DoubleMs")
    IniWrite(cfg["HoldMs"], IniFile, "Timing", "HoldMs")
    for key in KeyList
        IniWrite(cfg[key], IniFile, "Keys", key)
}

; ---------- 動作執行 ----------
ExecuteAction(name) {
    switch name {
        case "維持原功能": SetCapsLockState(!GetKeyState("CapsLock", "T"))
        case "中英切換": Send("^{Space}")
        case "大小寫鎖定": SetCapsLockState(!GetKeyState("CapsLock", "T"))
        case "全選": Send("^a")
        case "複製": Send("^c")
        case "貼上": Send("^v")
        case "剪下": Send("^x")
        case "復原": Send("^z")
        case "重做": Send("^y")
        case "儲存": Send("^s")
        case "尋找": Send("^f")
        case "取代": Send("^h")
        case "列印": Send("^p")
        case "右鍵選單": Send("+{F10}")
        case "Esc": Send("{Esc}")
        case "Enter": Send("{Enter}")
        case "Backspace": Send("{BS}")
        case "Delete": Send("{Del}")
        case "Tab": Send("{Tab}")
        case "顯示桌面": Send("#d")
        case "截圖": Send("#+s")
        case "鎖定電腦": DllCall("LockWorkStation")
        ; 維持原功能／無作用：什麼都不做
    }
}

MakeKeyHandler(key) {
    return (*) => ExecuteAction(cfg[key])
}

ApplyHotkeys() {
    global cfg, Paused, KeyList
    capsIdle := (cfg["CapsTap"] = "維持原功能"
        && (cfg["CapsDouble"] = "維持原功能" || cfg["CapsDouble"] = "無作用（停用）")
        && (cfg["CapsHold"] = "維持原功能" || cfg["CapsHold"] = "無作用（停用）"))
    Hotkey("$*CapsLock", CapsHandler, (!Paused && !capsIdle) ? "On" : "Off")
    for key in KeyList {
        active := (!Paused && cfg[key] != "維持原功能")
        Hotkey(key, MakeKeyHandler(key), active ? "On" : "Off")
    }
}

; ---------- CapsLock 三段式 ----------
otherKeyPressed := false
ih := InputHook("V")
ih.KeyOpt("{All}", "N")
ih.OnKeyDown := OnAnyKeyDown

OnAnyKeyDown(ihObj, vk, sc) {
    global otherKeyPressed
    if (vk != 0x14)  ; 0x14 = CapsLock 本身
        otherKeyPressed := true
}

ExecutePendingTap() {
    global pendingTap, cfg
    pendingTap := false
    ExecuteAction(cfg["CapsTap"])
}

CapsHandler(*) {
    global cfg, pendingTap, otherKeyPressed, ih
    count := 1
    if (pendingTap) {
        SetTimer(ExecutePendingTap, 0)
        pendingTap := false
        count := 2
    }
    holdAction := cfg["CapsHold"]
    modKey := ""
    switch holdAction {
        case "按住當 Ctrl": modKey := "LControl"
        case "按住當 Shift": modKey := "LShift"
        case "按住當 Alt": modKey := "LAlt"
        case "按住當 Win": modKey := "LWin"
    }
    otherKeyPressed := false
    ih.Start()
    if (modKey != "")
        Send("{" modKey " Down}")
    downTime := A_TickCount
    while GetKeyState("CapsLock", "P") {
        if (GetKeyState("LButton", "P") || GetKeyState("RButton", "P") || GetKeyState("MButton", "P"))
            otherKeyPressed := true
        Sleep(10)
    }
    duration := A_TickCount - downTime
    if (modKey != "")
        Send("{" modKey " Up}")
    ih.Stop()

    if (otherKeyPressed)
        return  ; 期間按了其他鍵，修飾鍵角色已完成，不觸發單按／雙擊／長按動作
    if (duration >= cfg["HoldMs"]) {
        if (modKey = "" && holdAction != "維持原功能" && holdAction != "無作用（停用）")
            ExecuteAction(holdAction)
        return
    }
    if (count = 2) {
        if (cfg["CapsDouble"] != "維持原功能" && cfg["CapsDouble"] != "無作用（停用）")
            ExecuteAction(cfg["CapsDouble"])
        return
    }
    if (cfg["CapsDouble"] = "無作用（停用）" || cfg["CapsDouble"] = "維持原功能") {
        ExecuteAction(cfg["CapsTap"])  ; 沒設雙擊，單按立即觸發
        return
    }
    pendingTap := true
    delay := Max(50, cfg["DoubleMs"] - duration)
    SetTimer(ExecutePendingTap, -delay)
}

; ---------- 設定畫面 ----------
ShowSettings(*) {
    global settingsGui, guiCtrls, cfg, KeyList, KeyLabels
    global ActionNames, TapNames, HoldNames
    if (settingsGui != "") {
        settingsGui.Show()
        return
    }
    g := Gui(, "FKeyStudio 功能鍵工作室 — 設定（原型 v0.2.1）")
    g.SetFont("s10", "Microsoft JhengHei")
    guiCtrls := Map()

    g.AddText("x10 y10 w90", "按鍵")
    g.AddText("x105 y10 w140", "單按")
    g.AddText("x250 y10 w140", "雙擊")
    g.AddText("x395 y10 w150", "長按")

    y := 36
    g.AddText("x10 y" y " w90", "CapsLock")
    guiCtrls["CapsTap"] := g.AddDropDownList("x105 y" (y - 3) " w140", TapNames)
    guiCtrls["CapsDouble"] := g.AddDropDownList("x250 y" (y - 3) " w140", TapNames)
    guiCtrls["CapsHold"] := g.AddDropDownList("x395 y" (y - 3) " w150", HoldNames)
    y += 30

    for key in KeyList {
        label := KeyLabels.Has(key) ? KeyLabels[key] : key
        g.AddText("x10 y" y " w90", label)
        guiCtrls[key] := g.AddDropDownList("x105 y" (y - 3) " w140", ActionNames)
        g.AddText("x250 y" y " w140 cGray", "—")
        g.AddText("x395 y" y " w150 cGray", "—")
        y += 28
    }

    y += 6
    g.AddText("x10 y" y " w90", "雙擊間隔")
    guiCtrls["DoubleMs"] := g.AddEdit("x105 y" (y - 3) " w60 Number")
    g.AddText("x170 y" y " w40", "ms")
    g.AddText("x250 y" y " w90", "長按判定")
    guiCtrls["HoldMs"] := g.AddEdit("x345 y" (y - 3) " w60 Number")
    g.AddText("x410 y" y " w40", "ms")
    y += 34
    g.AddText("x10 y" y " w540 cGray"
        , "提醒：雙擊有設定動作時，單按會延遲約 0.3 秒才觸發；F 鍵改掉會失去原功能（如 F2 重新命名、F5 重新整理）。")
    y += 40
    btnApply := g.AddButton("x105 y" y " w120 h32 Default", "套用並儲存")
    btnApply.OnEvent("Click", ApplySettings)
    btnPreset := g.AddButton("x235 y" y " w100 h32", "作者預設")
    btnPreset.OnEvent("Click", (*) => LoadPreset(false))
    btnReset := g.AddButton("x345 y" y " w100 h32", "全部還原")
    btnReset.OnEvent("Click", (*) => LoadPreset(true))
    btnClose := g.AddButton("x455 y" y " w90 h32", "關閉")
    btnClose.OnEvent("Click", CloseSettings)

    g.OnEvent("Close", OnSettingsClose)
    settingsGui := g
    RefreshControls()
    g.Show("w560")
}

RefreshControls() {
    global guiCtrls, cfg, KeyList
    guiCtrls["CapsTap"].Choose(cfg["CapsTap"])
    guiCtrls["CapsDouble"].Choose(cfg["CapsDouble"])
    guiCtrls["CapsHold"].Choose(cfg["CapsHold"])
    guiCtrls["DoubleMs"].Value := cfg["DoubleMs"]
    guiCtrls["HoldMs"].Value := cfg["HoldMs"]
    for key in KeyList
        guiCtrls[key].Choose(cfg[key])
}

ApplySettings(*) {
    global guiCtrls, cfg, KeyList
    cfg["CapsTap"] := guiCtrls["CapsTap"].Text
    cfg["CapsDouble"] := guiCtrls["CapsDouble"].Text
    cfg["CapsHold"] := guiCtrls["CapsHold"].Text
    cfg["DoubleMs"] := ClampMs(guiCtrls["DoubleMs"].Value, 300)
    cfg["HoldMs"] := ClampMs(guiCtrls["HoldMs"].Value, 250)
    for key in KeyList
        cfg[key] := guiCtrls[key].Text
    SaveCfg()
    ApplyHotkeys()
    ShowNotice("FKeyStudio：設定已套用並儲存")
}

ClampMs(value, fallback) {
    if (value = "")
        return fallback
    n := Integer(value)
    if (n < 100)
        n := 100
    if (n > 1000)
        n := 1000
    return n
}

OnSettingsClose(*) {
    global settingsGui
    settingsGui := ""
}

CloseSettings(*) {
    global settingsGui
    g := settingsGui
    settingsGui := ""
    if (g != "")
        g.Destroy()
}

LoadPreset(allOriginal) {
    global cfg, KeyList
    cfg := DefaultCfg()
    if (allOriginal) {
        cfg["CapsTap"] := "維持原功能"
        cfg["CapsDouble"] := "維持原功能"
        cfg["CapsHold"] := "維持原功能"
        for key in KeyList
            cfg[key] := "維持原功能"
    }
    RefreshControls()
    SaveCfg()
    ApplyHotkeys()
    ShowNotice("FKeyStudio：" (allOriginal ? "已全部還原" : "已套用作者預設"))
}

; ---------- 短暫提示（大字，2 秒自動消失） ----------
noticeGui := ""

ShowNotice(text) {
    global noticeGui
    HideNotice()
    g := Gui("+AlwaysOnTop -Caption +ToolWindow")
    g.BackColor := "202020"
    g.SetFont("s14", "Microsoft JhengHei")
    g.MarginX := 18
    g.MarginY := 14
    g.AddText("cWhite", text)
    g.Show("Hide AutoSize")
    g.GetPos(, , &w, &h)
    g.Show("NoActivate x" (A_ScreenWidth - w - 16) " y" (A_ScreenHeight - h - 56))
    noticeGui := g
    SetTimer(HideNotice, -2000)
}

HideNotice() {
    global noticeGui
    if (noticeGui != "") {
        noticeGui.Destroy()
        noticeGui := ""
    }
}

; ---------- 系統匣與暫停 ----------
TogglePause(*) {
    global Paused
    Paused := !Paused
    ApplyHotkeys()
    if (Paused)
        A_TrayMenu.Check("暫停置換")
    else
        A_TrayMenu.Uncheck("暫停置換")
    ShowNotice("FKeyStudio：" (Paused ? "已暫停全部置換" : "已啟用置換"))
}

^!p::TogglePause()

A_IconTip := "FKeyStudio 功能鍵工作室（原型 v0.2.1）"
A_TrayMenu.Delete()
A_TrayMenu.Add("開啟設定", ShowSettings)
A_TrayMenu.Add("暫停置換", TogglePause)
A_TrayMenu.Add()
A_TrayMenu.Add("結束", (*) => ExitApp())
A_TrayMenu.Default := "開啟設定"

; ---------- 啟動 ----------
if (!FileExist(IniFile) && FileExist(OldIniFile))
    FileCopy(OldIniFile, IniFile)
firstRun := !FileExist(IniFile)
LoadCfg()
if (firstRun)
    SaveCfg()
ApplyHotkeys()
if (firstRun)
    ShowSettings()
