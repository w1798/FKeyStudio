#Requires AutoHotkey v2.0
#SingleInstance Force
; ============================================================
; FKeyStudio 功能鍵工作室 v1.0.2
; ============================================================
; 使用說明：
;   - 第一次執行會開啟設定畫面，之後常駐系統匣，雙擊圖示開設定。
;   - CapsLock 可分別設定單按／雙擊／長按的動作；
;     F1–F12、滑鼠中鍵與側鍵可設定單按動作。
;   - 設定存在同目錄 FKeyStudio.ini，套用後即時生效。
;   - 設定畫面上方可切換介面語言（中文／English），預設中文。
;   - F1–F12 可選「啟動程式…」，挑一個執行檔，按下該鍵就開啟。
;   - Ctrl+Alt+P 暫停／啟用全部置換。
;   - 注意：雙擊有設定動作時，單按要等確認不是雙擊才觸發，
;     會有約 0.3 秒延遲；雙擊設「維持原功能／無作用」則單按立即觸發。
;
; How to use:
;   - On first run the settings window opens; afterwards the app
;     stays in the system tray. Double-click the tray icon for settings.
;   - CapsLock can have separate actions for tap / double-tap / hold;
;     F1-F12 and the mouse middle/side buttons take a single action.
;   - Settings are stored in FKeyStudio.ini next to the program
;     and take effect immediately when applied.
;   - Switch the UI language (中文 / English) at the top of the
;     settings window. Chinese is the default.
;   - F1-F12 can be set to "Launch program..." to open an executable.
;   - Ctrl+Alt+P pauses / resumes all remapping.
;   - Note: if double-tap has an action, a single tap waits about
;     0.3s to make sure it is not a double-tap. Set double-tap to
;     "Original function" or "No action" for an instant tap.
; ============================================================

; ---------- 動作庫（內部代號，ini 存代號不存顯示文字） ----------
; ---------- Action library (internal IDs; the ini stores IDs, not labels) ----------
ActionIds := ["original", "disabled", "ime_toggle", "caps_toggle"
    , "select_all", "copy", "paste", "cut", "undo", "redo", "save", "find"
    , "replace", "print", "context_menu", "esc", "enter", "backspace"
    , "delete", "tab", "show_desktop", "screenshot", "lock_pc"]
TapIds := ActionIds  ; Caps 單按／雙擊與其他鍵同一份清單 / Caps tap & double-tap share this list
FKeyIds := ActionIds.Clone()
FKeyIds.Push("launch")  ; 只有 F1–F12 可啟動程式 / only F1-F12 can launch a program
HoldIds := ["original", "disabled", "hold_ctrl", "hold_shift"
    , "hold_alt", "hold_win"]
for i, id in ActionIds
    if (i > 2)
        HoldIds.Push(id)

LabelZh := Map(
    "original", "維持原功能", "disabled", "無作用（停用）"
    , "ime_toggle", "中英切換", "caps_toggle", "大小寫鎖定"
    , "select_all", "全選", "copy", "複製", "paste", "貼上", "cut", "剪下"
    , "undo", "復原", "redo", "重做", "save", "儲存", "find", "尋找"
    , "replace", "取代", "print", "列印", "context_menu", "右鍵選單"
    , "esc", "Esc", "enter", "Enter", "backspace", "Backspace"
    , "delete", "Delete", "tab", "Tab", "show_desktop", "顯示桌面"
    , "screenshot", "截圖", "lock_pc", "鎖定電腦"
    , "launch", "啟動程式…"
    , "hold_ctrl", "按住當 Ctrl", "hold_shift", "按住當 Shift"
    , "hold_alt", "按住當 Alt", "hold_win", "按住當 Win")
LabelEn := Map(
    "original", "Original function", "disabled", "No action (disabled)"
    , "ime_toggle", "IME toggle (Ctrl+Space)", "caps_toggle", "Caps Lock toggle"
    , "select_all", "Select all", "copy", "Copy", "paste", "Paste", "cut", "Cut"
    , "undo", "Undo", "redo", "Redo", "save", "Save", "find", "Find"
    , "replace", "Replace", "print", "Print", "context_menu", "Context menu"
    , "esc", "Esc", "enter", "Enter", "backspace", "Backspace"
    , "delete", "Delete", "tab", "Tab", "show_desktop", "Show desktop"
    , "screenshot", "Screenshot", "lock_pc", "Lock PC"
    , "launch", "Launch program..."
    , "hold_ctrl", "Hold as Ctrl", "hold_shift", "Hold as Shift"
    , "hold_alt", "Hold as Alt", "hold_win", "Hold as Win")

; 舊版 ini 存中文動作名稱，讀取時自動轉成代號
; Older ini files stored Chinese action names; convert them to IDs on load.
LegacyNames := Map()
for id, name in LabelZh
    LegacyNames[name] := id

; ---------- 介面文字 / UI strings ----------
Str := Map(
    "zh", Map(
        "title", "FKeyStudio 功能鍵工作室 — 設定（v1.0.2）"
        , "trayTip", "FKeyStudio 功能鍵工作室（v1.0.2）"
        , "language", "語言 / Language"
        , "key", "按鍵", "tap", "單按", "double", "雙擊", "hold", "長按"
        , "middle", "滑鼠中鍵", "side1", "滑鼠側鍵1", "side2", "滑鼠側鍵2"
        , "doubleMs", "雙擊間隔", "holdMs", "長按判定"
        , "reminder", "提醒：雙擊有設定動作時，單按會延遲約 0.3 秒才觸發；F 鍵改掉會失去原功能（如 F2 重新命名、F5 重新整理）。"
        , "apply", "套用並儲存", "preset", "作者預設", "reset", "全部還原"
        , "close", "關閉", "openSettings", "開啟設定", "pause", "暫停置換"
        , "exit", "結束"
        , "applied", "FKeyStudio：設定已套用並儲存"
        , "presetDone", "FKeyStudio：已套用作者預設"
        , "resetDone", "FKeyStudio：已全部還原"
        , "paused", "FKeyStudio：已暫停全部置換"
        , "resumed", "FKeyStudio：已啟用置換"
        , "langDone", "FKeyStudio：語言已切換為中文"
        , "launchPick", "選擇要啟動的程式"
        , "launchMissing", "FKeyStudio：找不到程式 "
        , "launchNone", "（尚未選擇程式，點此選擇）"),
    "en", Map(
        "title", "FKeyStudio — Settings (v1.0.2)"
        , "trayTip", "FKeyStudio (v1.0.2)"
        , "language", "語言 / Language"
        , "key", "Key", "tap", "Tap", "double", "Double-tap", "hold", "Hold"
        , "middle", "Mouse middle", "side1", "Mouse side 1", "side2", "Mouse side 2"
        , "doubleMs", "Double-tap interval", "holdMs", "Hold threshold"
        , "reminder", "Note: with a double-tap action set, a single tap is delayed about 0.3s. Remapped F keys lose their original function (e.g. F2 rename, F5 refresh)."
        , "apply", "Apply && save", "preset", "Author preset", "reset", "Reset all"
        , "close", "Close", "openSettings", "Settings", "pause", "Pause remapping"
        , "exit", "Exit"
        , "applied", "FKeyStudio: settings applied and saved"
        , "presetDone", "FKeyStudio: author preset applied"
        , "resetDone", "FKeyStudio: all keys reset"
        , "paused", "FKeyStudio: remapping paused"
        , "resumed", "FKeyStudio: remapping resumed"
        , "langDone", "FKeyStudio: language switched to English"
        , "launchPick", "Choose a program to launch"
        , "launchMissing", "FKeyStudio: program not found: "
        , "launchNone", "(no program chosen; click to choose)"))

L(key) {
    global cfg, Str
    return Str[cfg["Language"]][key]
}

LabelsFor(ids) {
    global cfg, LabelZh, LabelEn
    labels := (cfg["Language"] = "en") ? LabelEn : LabelZh
    result := []
    for id in ids
        result.Push(labels[id])
    return result
}

IndexOf(list, value) {
    for i, item in list
        if (item = value)
            return i
    return 1
}

FKeys := ["F1","F2","F3","F4","F5","F6","F7","F8","F9","F10","F11","F12"]
KeyList := FKeys.Clone()
KeyList.Push("MButton", "XButton1", "XButton2")

IsFKey(key) {
    global FKeys
    for k in FKeys
        if (k = key)
            return true
    return false
}

IniFile := A_ScriptDir "\FKeyStudio.ini"
OldIniFile := A_ScriptDir "\KeyRemap.ini"  ; 舊名設定檔，首次執行自動搬移 / old-name ini, moved on first run
cfg := Map()
cfgMigrated := false
Paused := false
settingsGui := ""
guiCtrls := Map()
pendingTap := false

; ---------- 預設值（作者預設） / Defaults (author preset) ----------
DefaultCfg() {
    global KeyList, FKeys
    d := Map()
    d["Language"] := "zh"
    d["CapsTap"] := "ime_toggle"
    d["CapsDouble"] := "caps_toggle"
    d["CapsHold"] := "hold_ctrl"
    d["DoubleMs"] := 300
    d["HoldMs"] := 250
    defaults := Map("F1","select_all","F2","copy","F3","paste","F4","find"
        ,"F6","save","F7","cut","F8","context_menu","MButton","context_menu")
    for key in KeyList
        d[key] := defaults.Has(key) ? defaults[key] : "original"
    for key in FKeys
        d[key "_Path"] := ""
    return d
}

NormalizeAction(value, ids, fallback) {
    global LegacyNames, cfgMigrated
    if (LegacyNames.Has(value)) {
        cfgMigrated := true
        value := LegacyNames[value]
    }
    for id in ids
        if (id = value)
            return value
    return fallback
}

LoadCfg() {
    global cfg, IniFile, KeyList, FKeys, TapIds, HoldIds, ActionIds, FKeyIds
    d := DefaultCfg()
    cfg := Map()
    lang := IniRead(IniFile, "General", "Language", d["Language"])
    cfg["Language"] := (lang = "en") ? "en" : "zh"
    legacyEnabled := Integer(IniRead(IniFile, "CapsLock", "Enabled", 1))
    cfg["CapsTap"] := NormalizeAction(IniRead(IniFile, "CapsLock", "Tap", d["CapsTap"]), TapIds, d["CapsTap"])
    cfg["CapsDouble"] := NormalizeAction(IniRead(IniFile, "CapsLock", "Double", d["CapsDouble"]), TapIds, d["CapsDouble"])
    cfg["CapsHold"] := NormalizeAction(IniRead(IniFile, "CapsLock", "Hold", d["CapsHold"]), HoldIds, d["CapsHold"])
    cfg["DoubleMs"] := Integer(IniRead(IniFile, "Timing", "DoubleMs", d["DoubleMs"]))
    cfg["HoldMs"] := Integer(IniRead(IniFile, "Timing", "HoldMs", d["HoldMs"]))
    for key in KeyList
        cfg[key] := NormalizeAction(IniRead(IniFile, "Keys", key, d[key])
            , IsFKey(key) ? FKeyIds : ActionIds, d[key])
    for key in FKeys
        cfg[key "_Path"] := IniRead(IniFile, "Keys", key "_Path", "")
    if (!legacyEnabled) {  ; 舊版取消勾選＝Caps 全部還原 / old unchecked box = Caps fully original
        cfg["CapsTap"] := "original"
        cfg["CapsDouble"] := "original"
        cfg["CapsHold"] := "original"
    }
}

SaveCfg() {
    global cfg, IniFile, KeyList, FKeys
    IniDelete(IniFile, "CapsLock", "Enabled")  ; 舊版勾選欄位，清除避免重複遷移 / drop legacy field
    IniWrite(cfg["Language"], IniFile, "General", "Language")
    IniWrite(cfg["CapsTap"], IniFile, "CapsLock", "Tap")
    IniWrite(cfg["CapsDouble"], IniFile, "CapsLock", "Double")
    IniWrite(cfg["CapsHold"], IniFile, "CapsLock", "Hold")
    IniWrite(cfg["DoubleMs"], IniFile, "Timing", "DoubleMs")
    IniWrite(cfg["HoldMs"], IniFile, "Timing", "HoldMs")
    for key in KeyList
        IniWrite(cfg[key], IniFile, "Keys", key)
    for key in FKeys
        IniWrite(cfg[key "_Path"], IniFile, "Keys", key "_Path")
}

; ---------- 動作執行 / Action execution ----------
ExecuteAction(id, key := "") {
    global cfg
    switch id {
        case "original": SetCapsLockState(!GetKeyState("CapsLock", "T"))
        case "ime_toggle": Send("^{Space}")
        case "caps_toggle": SetCapsLockState(!GetKeyState("CapsLock", "T"))
        case "select_all": Send("^a")
        case "copy": Send("^c")
        case "paste": Send("^v")
        case "cut": Send("^x")
        case "undo": Send("^z")
        case "redo": Send("^y")
        case "save": Send("^s")
        case "find": Send("^f")
        case "replace": Send("^h")
        case "print": Send("^p")
        case "context_menu": Send("+{F10}")
        case "esc": Send("{Esc}")
        case "enter": Send("{Enter}")
        case "backspace": Send("{BS}")
        case "delete": Send("{Del}")
        case "tab": Send("{Tab}")
        case "show_desktop": Send("#d")
        case "screenshot": Send("#+s")
        case "lock_pc": DllCall("LockWorkStation")
        case "launch":
            path := (key != "") ? cfg[key "_Path"] : ""
            if (path = "" || !FileExist(path)) {
                ShowNotice(L("launchMissing") path)
                return
            }
            SplitPath(path, , &dir)
            try Run('"' path '"', dir)
            catch
                ShowNotice(L("launchMissing") path)
        ; original／disabled：什麼都不做（original 只在 Caps 單按時到這裡）
        ; original / disabled: do nothing (original only reaches here via Caps tap)
    }
}

MakeKeyHandler(key) {
    return (*) => ExecuteAction(cfg[key], key)
}

ApplyHotkeys() {
    global cfg, Paused, KeyList
    capsIdle := (cfg["CapsTap"] = "original"
        && (cfg["CapsDouble"] = "original" || cfg["CapsDouble"] = "disabled")
        && (cfg["CapsHold"] = "original" || cfg["CapsHold"] = "disabled"))
    Hotkey("$*CapsLock", CapsHandler, (!Paused && !capsIdle) ? "On" : "Off")
    for key in KeyList {
        active := (!Paused && cfg[key] != "original")
        Hotkey(key, MakeKeyHandler(key), active ? "On" : "Off")
    }
}

; ---------- CapsLock 三段式 / CapsLock tap, double-tap, hold ----------
otherKeyPressed := false
ih := InputHook("V")
ih.KeyOpt("{All}", "N")
ih.OnKeyDown := OnAnyKeyDown

OnAnyKeyDown(ihObj, vk, sc) {
    global otherKeyPressed
    if (vk != 0x14)  ; 0x14 = CapsLock 本身 / CapsLock itself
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
        case "hold_ctrl": modKey := "LControl"
        case "hold_shift": modKey := "LShift"
        case "hold_alt": modKey := "LAlt"
        case "hold_win": modKey := "LWin"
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
        return  ; 期間按了其他鍵，修飾鍵角色已完成 / another key was used; modifier role done
    if (duration >= cfg["HoldMs"]) {
        if (modKey = "" && holdAction != "original" && holdAction != "disabled")
            ExecuteAction(holdAction)
        return
    }
    if (count = 2) {
        if (cfg["CapsDouble"] != "original" && cfg["CapsDouble"] != "disabled")
            ExecuteAction(cfg["CapsDouble"])
        return
    }
    if (cfg["CapsDouble"] = "disabled" || cfg["CapsDouble"] = "original") {
        ExecuteAction(cfg["CapsTap"])  ; 沒設雙擊，單按立即觸發 / no double-tap: fire tap now
        return
    }
    pendingTap := true
    delay := Max(50, cfg["DoubleMs"] - duration)
    SetTimer(ExecutePendingTap, -delay)
}

; ---------- 設定畫面 / Settings window ----------
ShowSettings(*) {
    global settingsGui, guiCtrls, cfg, KeyList
    global ActionIds, FKeyIds, TapIds, HoldIds
    if (settingsGui != "") {
        settingsGui.Show()
        return
    }
    g := Gui(, L("title"))
    g.SetFont("s10", "Microsoft JhengHei")
    guiCtrls := Map()

    g.AddText("x10 y13 w120", L("language"))
    langCtrl := g.AddDropDownList("x135 y10 w180", ["中文（繁體）", "English"])
    langCtrl.Choose(cfg["Language"] = "en" ? 2 : 1)
    langCtrl.OnEvent("Change", OnLanguageChange)
    guiCtrls["Language"] := langCtrl

    g.AddText("x10 y44 w90", L("key"))
    g.AddText("x105 y44 w140", L("tap"))
    g.AddText("x250 y44 w140", L("double"))
    g.AddText("x395 y44 w150", L("hold"))

    y := 70
    g.AddText("x10 y" y " w90", "CapsLock")
    guiCtrls["CapsTap"] := g.AddDropDownList("x105 y" (y - 3) " w140", LabelsFor(TapIds))
    guiCtrls["CapsDouble"] := g.AddDropDownList("x250 y" (y - 3) " w140", LabelsFor(TapIds))
    guiCtrls["CapsHold"] := g.AddDropDownList("x395 y" (y - 3) " w150", LabelsFor(HoldIds))
    y += 30

    keyLabels := Map("MButton", L("middle"), "XButton1", L("side1"), "XButton2", L("side2"))
    for key in KeyList {
        label := keyLabels.Has(key) ? keyLabels[key] : key
        g.AddText("x10 y" y " w90", label)
        if (IsFKey(key)) {
            guiCtrls[key] := g.AddDropDownList("x105 y" (y - 3) " w140", LabelsFor(FKeyIds))
            guiCtrls[key].OnEvent("Change", MakeLaunchHandler(key))
            pathCtrl := g.AddText("x250 y" y " w295 cGray", "")
            pathCtrl.OnEvent("Click", MakePickHandler(key))
            guiCtrls[key "Path"] := pathCtrl
        } else {
            guiCtrls[key] := g.AddDropDownList("x105 y" (y - 3) " w140", LabelsFor(ActionIds))
            g.AddText("x250 y" y " w140 cGray", "—")
            g.AddText("x395 y" y " w150 cGray", "—")
        }
        y += 28
    }

    y += 6
    g.AddText("x10 y" y " w90", L("doubleMs"))
    guiCtrls["DoubleMs"] := g.AddEdit("x105 y" (y - 3) " w60 Number")
    g.AddText("x170 y" y " w40", "ms")
    g.AddText("x250 y" y " w90", L("holdMs"))
    guiCtrls["HoldMs"] := g.AddEdit("x345 y" (y - 3) " w60 Number")
    g.AddText("x410 y" y " w40", "ms")
    y += 34
    g.AddText("x10 y" y " w540 cGray", L("reminder"))
    y += 40
    btnApply := g.AddButton("x105 y" y " w120 h32 Default", L("apply"))
    btnApply.OnEvent("Click", ApplySettings)
    btnPreset := g.AddButton("x235 y" y " w100 h32", L("preset"))
    btnPreset.OnEvent("Click", (*) => LoadPreset(false))
    btnReset := g.AddButton("x345 y" y " w100 h32", L("reset"))
    btnReset.OnEvent("Click", (*) => LoadPreset(true))
    btnClose := g.AddButton("x455 y" y " w90 h32", L("close"))
    btnClose.OnEvent("Click", CloseSettings)

    g.OnEvent("Close", OnSettingsClose)
    settingsGui := g
    RefreshControls()
    g.Show("w560")
}

RefreshControls() {
    global guiCtrls, cfg, KeyList, TapIds, HoldIds, ActionIds, FKeyIds
    guiCtrls["CapsTap"].Choose(IndexOf(TapIds, cfg["CapsTap"]))
    guiCtrls["CapsDouble"].Choose(IndexOf(TapIds, cfg["CapsDouble"]))
    guiCtrls["CapsHold"].Choose(IndexOf(HoldIds, cfg["CapsHold"]))
    guiCtrls["DoubleMs"].Value := cfg["DoubleMs"]
    guiCtrls["HoldMs"].Value := cfg["HoldMs"]
    for key in KeyList {
        guiCtrls[key].Choose(IndexOf(IsFKey(key) ? FKeyIds : ActionIds, cfg[key]))
        if (IsFKey(key))
            UpdatePathLabel(key)
    }
}

; 把畫面上的選擇讀回 cfg（不存檔）/ Read controls back into cfg (no save)
ReadControls() {
    global guiCtrls, cfg, KeyList, TapIds, HoldIds, ActionIds, FKeyIds
    cfg["CapsTap"] := TapIds[Max(1, guiCtrls["CapsTap"].Value)]
    cfg["CapsDouble"] := TapIds[Max(1, guiCtrls["CapsDouble"].Value)]
    cfg["CapsHold"] := HoldIds[Max(1, guiCtrls["CapsHold"].Value)]
    cfg["DoubleMs"] := ClampMs(guiCtrls["DoubleMs"].Value, 300)
    cfg["HoldMs"] := ClampMs(guiCtrls["HoldMs"].Value, 250)
    for key in KeyList
        cfg[key] := (IsFKey(key) ? FKeyIds : ActionIds)[Max(1, guiCtrls[key].Value)]
}

; 選「啟動程式…」時跳檔案選擇；取消且沒選過程式就退回維持原功能
; Picking "Launch program..." opens a file dialog; cancelling with no
; program chosen yet reverts the dropdown to Original function.
MakeLaunchHandler(key) {
    return (ctrl, *) => OnLaunchSelected(key, ctrl)
}

MakePickHandler(key) {
    return (*) => OnPathLabelClick(key)
}

; 只有該鍵已選「啟動程式…」時，點路徑文字才重選；其他動作點了沒反應
; Clicking the path text re-picks only when the key is set to launch.
OnPathLabelClick(key) {
    global guiCtrls, FKeyIds
    if (FKeyIds[Max(1, guiCtrls[key].Value)] = "launch")
        PickLaunchProgram(key)
}

OnLaunchSelected(key, ctrl) {
    global FKeyIds, cfg
    if (FKeyIds[Max(1, ctrl.Value)] != "launch") {
        UpdatePathLabel(key)
        return
    }
    if (!PickLaunchProgram(key) && cfg[key "_Path"] = "")
        ctrl.Choose(1)  ; 取消且沒選過，退回維持原功能 / cancelled, revert
    UpdatePathLabel(key)
}

PickLaunchProgram(key) {
    global cfg, guiCtrls, FKeyIds
    startDir := ""
    if (cfg[key "_Path"] != "")
        SplitPath(cfg[key "_Path"], , &startDir)
    picked := FileSelect(3, startDir, L("launchPick") " (" key ")"
        , "Programs (*.exe; *.bat; *.cmd; *.lnk; *.vbs)")
    if (picked = "")
        return false
    cfg[key "_Path"] := picked
    guiCtrls[key].Choose(IndexOf(FKeyIds, "launch"))
    UpdatePathLabel(key)
    return true
}

UpdatePathLabel(key) {
    global cfg, guiCtrls, FKeyIds
    if (!guiCtrls.Has(key "Path"))
        return
    isLaunch := (FKeyIds[Max(1, guiCtrls[key].Value)] = "launch")
    if (!isLaunch)
        guiCtrls[key "Path"].Text := "—"
    else if (cfg[key "_Path"] = "")
        guiCtrls[key "Path"].Text := L("launchNone")
    else
        guiCtrls[key "Path"].Text := cfg[key "_Path"]
}

OnLanguageChange(ctrl, *) {
    global cfg, settingsGui
    ReadControls()  ; 保留畫面上未套用的選擇 / keep unapplied choices on screen
    cfg["Language"] := (ctrl.Value = 2) ? "en" : "zh"
    SaveCfg()
    ApplyHotkeys()
    BuildTrayMenu()
    g := settingsGui
    settingsGui := ""
    if (g != "")
        g.Destroy()
    ShowSettings()
    ShowNotice(L("langDone"))
}

ApplySettings(*) {
    ReadControls()
    SaveCfg()
    ApplyHotkeys()
    ShowNotice(L("applied"))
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
    lang := cfg["Language"]  ; 預設／還原不改語言 / preset & reset keep the language
    cfg := DefaultCfg()
    cfg["Language"] := lang
    if (allOriginal) {
        cfg["CapsTap"] := "original"
        cfg["CapsDouble"] := "original"
        cfg["CapsHold"] := "original"
        for key in KeyList
            cfg[key] := "original"
    }
    RefreshControls()
    SaveCfg()
    ApplyHotkeys()
    ShowNotice(allOriginal ? L("resetDone") : L("presetDone"))
}

; ---------- 短暫提示（大字，2 秒自動消失） ----------
; ---------- Brief notice (large text, auto-hides after 2s) ----------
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

; ---------- 系統匣與暫停 / Tray menu and pause ----------
BuildTrayMenu() {
    global Paused
    A_IconTip := L("trayTip")
    A_TrayMenu.Delete()
    A_TrayMenu.Add(L("openSettings"), ShowSettings)
    A_TrayMenu.Add(L("pause"), TogglePause)
    A_TrayMenu.Add()
    A_TrayMenu.Add(L("exit"), (*) => ExitApp())
    A_TrayMenu.Default := L("openSettings")
    if (Paused)
        A_TrayMenu.Check(L("pause"))
}

TogglePause(*) {
    global Paused
    Paused := !Paused
    ApplyHotkeys()
    if (Paused)
        A_TrayMenu.Check(L("pause"))
    else
        A_TrayMenu.Uncheck(L("pause"))
    ShowNotice(Paused ? L("paused") : L("resumed"))
}

^!p::TogglePause()

; ---------- 啟動 / Startup ----------
if (!FileExist(IniFile) && FileExist(OldIniFile))
    FileCopy(OldIniFile, IniFile)
firstRun := !FileExist(IniFile)
LoadCfg()
if (firstRun || cfgMigrated)
    SaveCfg()  ; 首次執行或舊中文設定轉代號後寫回 / first run, or persist ID migration
BuildTrayMenu()
ApplyHotkeys()
if (firstRun)
    ShowSettings()
