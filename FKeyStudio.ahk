#Requires AutoHotkey v2.0
#SingleInstance Force
; ============================================================
; FKeyStudio 功能鍵工作室 v1.0.4
; ============================================================
; 使用說明：
;   - 第一次執行會開啟設定畫面，之後常駐系統匣，雙擊圖示開設定。
;   - CapsLock 可分別設定單按／雙擊／長按的動作；
;     F1–F12、滑鼠中鍵與側鍵可設定單按動作。
;   - 設定存在同目錄 FKeyStudio.ini，套用後即時生效。
;   - 設定畫面上方可切換介面語言（中文／English），預設中文。
;   - F1–F12 可選「啟動程式…」，挑一個執行檔，按下該鍵就開啟。
;   - Ctrl+Q（可在設定改）叫出剪貼簿歷史（文字筆數可設定（預設 10、最多 30）＋常用字串），
;     Enter 或滑鼠點一下貼上純文字；直接 Ctrl+V 則保留原格式。
;     歷史只放記憶體不存檔，常用字串存在 ini，可在設定關閉記錄。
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
;   - Ctrl+Q (changeable in settings) opens clipboard history (configurable count, default 10, max 30 + pinned
;     strings); Enter or click pastes plain text. Plain Ctrl+V keeps
;     the original formatting. History is memory-only; pinned strings
;     are stored in the ini. Recording can be turned off in settings.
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
    , "delete", "tab", "show_desktop", "screenshot", "lock_pc", "plain_paste"
    , "volume_up", "volume_down", "volume_mute", "media_play", "media_next", "always_on_top"]
TapIds := ActionIds  ; Caps 單按／雙擊與其他鍵同一份清單 / Caps tap & double-tap share this list
FKeyIds := ActionIds.Clone()
FKeyIds.Push("launch", "clip_history", "custom_key")  ; 只有 F1–F12 有這兩項 / F1-F12 only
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
    , "screenshot", "截圖", "lock_pc", "鎖定電腦", "plain_paste", "純文字貼上"
    , "volume_up", "音量加大", "volume_down", "音量減小", "volume_mute", "靜音"
    , "media_play", "播放／暫停", "media_next", "下一首", "always_on_top", "視窗置頂切換"
    , "launch", "啟動程式…", "clip_history", "剪貼簿歷史", "custom_key", "自訂快捷鍵…"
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
    , "screenshot", "Screenshot", "lock_pc", "Lock PC", "plain_paste", "Paste plain text"
    , "volume_up", "Volume up", "volume_down", "Volume down", "volume_mute", "Mute"
    , "media_play", "Play/Pause", "media_next", "Next track", "always_on_top", "Toggle always on top"
    , "launch", "Launch program...", "clip_history", "Clipboard history", "custom_key", "Custom hotkey..."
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
        "title", "FKeyStudio 功能鍵工作室 — 設定（v1.0.4）"
        , "trayTip", "FKeyStudio 功能鍵工作室（v1.0.4）"
        , "language", "語言 / Language"
        , "key", "按鍵", "tap", "單按", "double", "雙擊", "hold", "長按"
        , "middle", "滑鼠中鍵", "side1", "滑鼠側鍵1", "side2", "滑鼠側鍵2"
        , "doubleMs", "雙擊間隔", "holdMs", "長按判定"
        , "reminder", "提醒：雙擊有設定動作時，單按會延遲約 0.3 秒才觸發；F 鍵改掉會失去原功能（如 F2 重新命名、F5 重新整理）。"
        , "apply", "套用並離開", "preset", "作者預設", "reset", "全部還原"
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
        , "launchNone", "（尚未選擇程式，點此選擇）"
        , "clipEnable", "啟用剪貼簿歷史"
        , "clipHotkey", "叫出清單快捷鍵"
        , "clipHotkeyHint", "（點欄位後按組合鍵，清空＝停用）"
        , "clipPins", "常用字串管理…"
        , "clipTitle", "剪貼簿（點選或數字鍵貼上，/ 搜尋，F 加最愛，U 移除，D 刪除，Esc 關閉）"
        , "clipEmpty", "（尚無歷史紀錄）"
        , "pinTitle", "常用字串管理（雙擊可修改）"
        , "pinAdd", "新增", "pinDelete", "刪除選取", "pinUp", "上移", "pinDown", "下移", "pinConfirm", "確認"
        , "clipMax", "歷史筆數（最多 30）"
        , "pinPos", "常用字串位置"
        , "customNone", "（尚未設定，點此設定）"
        , "customTitle", "自訂快捷鍵"
        , "customHint", "勾修飾鍵並選按鍵"
        , "autoStart", "開機自動啟動"
        , "layers", "進階層設定（Ctrl+F／Alt+F）…"
        , "layerTitle", "進階層設定", "applyClose", "套用並關閉"
        , "pinPosStart", "開頭", "pinPosMiddle", "中間（第 10 筆後）", "pinPosEnd", "結尾"),
    "en", Map(
        "title", "FKeyStudio — Settings (v1.0.4)"
        , "trayTip", "FKeyStudio (v1.0.4)"
        , "language", "語言 / Language"
        , "key", "Key", "tap", "Tap", "double", "Double-tap", "hold", "Hold"
        , "middle", "Mouse middle", "side1", "Mouse side 1", "side2", "Mouse side 2"
        , "doubleMs", "Double-tap interval", "holdMs", "Hold threshold"
        , "reminder", "Note: with a double-tap action set, a single tap is delayed about 0.3s. Remapped F keys lose their original function (e.g. F2 rename, F5 refresh)."
        , "apply", "Apply && exit", "preset", "Author preset", "reset", "Reset all"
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
        , "launchNone", "(no program chosen; click to choose)"
        , "clipEnable", "Enable clipboard history"
        , "clipHotkey", "History hotkey"
        , "clipHotkeyHint", "(click field, press keys; empty = off)"
        , "clipPins", "Manage pinned strings..."
        , "clipTitle", "Clipboard (click/number pastes, / search, F favorite, U unfavorite, D delete, Esc closes)"
        , "clipEmpty", "(no history yet)"
        , "pinTitle", "Pinned strings (double-click to edit)"
        , "pinAdd", "Add", "pinDelete", "Delete selected", "pinUp", "Move up", "pinDown", "Move down", "pinConfirm", "Confirm"
        , "clipMax", "History items (max 30)"
        , "pinPos", "Pinned position"
        , "customNone", "(not set; click to set)"
        , "customTitle", "Custom hotkey"
        , "customHint", "Tick modifiers and pick a key"
        , "autoStart", "Start with Windows"
        , "layers", "Advanced layers (Ctrl+F / Alt+F)..."
        , "layerTitle", "Advanced layers", "applyClose", "Apply && close"
        , "pinPosStart", "Start", "pinPosMiddle", "Middle (after 10th)", "pinPosEnd", "End"))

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
    d["ClipEnabled"] := 1
    d["ClipHotkey"] := "^q"
    d["ClipMax"] := 10
    d["PinPos"] := "start"
    d["AutoStart"] := 0
    d["DoubleMs"] := 300
    d["HoldMs"] := 250
    defaults := Map("F1","select_all","F2","copy","F3","paste","F4","find"
        ,"F6","save","F7","cut","F8","context_menu","MButton","context_menu")
    for key in KeyList
        d[key] := defaults.Has(key) ? defaults[key] : "original"
    for key in FKeys {
        d[key "_Path"] := ""
        d[key "_Keys"] := ""
    }
    for prefix in ["Ctrl", "Alt"] {
        for key in FKeys {
            d[prefix key] := "original"
            d[prefix key "_Path"] := ""
            d[prefix key "_Keys"] := ""
        }
    }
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

NormalizeHotkey(hk) {
    if RegExMatch(hk, "^([#^!+~$]*)([A-Z])$", &m)
        return m[1] StrLower(m[2])
    return hk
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
    cfg["ClipEnabled"] := Integer(IniRead(IniFile, "Clipboard", "Enabled", d["ClipEnabled"]))
    cfg["ClipHotkey"] := NormalizeHotkey(IniRead(IniFile, "Clipboard", "Hotkey", d["ClipHotkey"]))
    cfg["ClipMax"] := Max(1, Min(30, Integer(IniRead(IniFile, "Clipboard", "MaxItems", d["ClipMax"]))))
    cfg["PinPos"] := IniRead(IniFile, "Clipboard", "PinPosition", d["PinPos"])
    cfg["AutoStart"] := Integer(IniRead(IniFile, "General", "AutoStart", d["AutoStart"]))
    cfg["DoubleMs"] := Integer(IniRead(IniFile, "Timing", "DoubleMs", d["DoubleMs"]))
    cfg["HoldMs"] := Integer(IniRead(IniFile, "Timing", "HoldMs", d["HoldMs"]))
    for key in KeyList
        cfg[key] := NormalizeAction(IniRead(IniFile, "Keys", key, d[key])
            , IsFKey(key) ? FKeyIds : ActionIds, d[key])
    for key in FKeys {
        cfg[key "_Path"] := IniRead(IniFile, "Keys", key "_Path", "")
        cfg[key "_Keys"] := IniRead(IniFile, "Keys", key "_Keys", "")
    }
    for prefix in ["Ctrl", "Alt"] {
        for key in FKeys {
            lk := prefix key
            cfg[lk] := NormalizeAction(IniRead(IniFile, "Layers", lk, "original"), FKeyIds, "original")
            cfg[lk "_Path"] := IniRead(IniFile, "Layers", lk "_Path", "")
            cfg[lk "_Keys"] := IniRead(IniFile, "Layers", lk "_Keys", "")
        }
    }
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
    IniWrite(cfg["ClipEnabled"], IniFile, "Clipboard", "Enabled")
    IniWrite(cfg["ClipHotkey"], IniFile, "Clipboard", "Hotkey")
    IniWrite(cfg["ClipMax"], IniFile, "Clipboard", "MaxItems")
    IniWrite(cfg["PinPos"], IniFile, "Clipboard", "PinPosition")
    IniWrite(cfg["AutoStart"], IniFile, "General", "AutoStart")
    IniWrite(cfg["DoubleMs"], IniFile, "Timing", "DoubleMs")
    IniWrite(cfg["HoldMs"], IniFile, "Timing", "HoldMs")
    for key in KeyList
        IniWrite(cfg[key], IniFile, "Keys", key)
    for key in FKeys {
        IniWrite(cfg[key "_Path"], IniFile, "Keys", key "_Path")
        IniWrite(cfg[key "_Keys"], IniFile, "Keys", key "_Keys")
    }
    for prefix in ["Ctrl", "Alt"] {
        for key in FKeys {
            lk := prefix key
            IniWrite(cfg[lk], IniFile, "Layers", lk)
            IniWrite(cfg[lk "_Path"], IniFile, "Layers", lk "_Path")
            IniWrite(cfg[lk "_Keys"], IniFile, "Layers", lk "_Keys")
        }
    }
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
        case "plain_paste":
            text := A_Clipboard
            if (text != "") {
                global clipIgnoreNext
                clipIgnoreNext := true
                A_Clipboard := text  ; 去格式 / strip formatting
                Send("^v")
            }
        case "volume_up": Send("{Volume_Up}")
        case "volume_down": Send("{Volume_Down}")
        case "volume_mute": Send("{Volume_Mute}")
        case "media_play": Send("{Media_Play_Pause}")
        case "media_next": Send("{Media_Next}")
        case "always_on_top":
            hwnd := WinExist("A")
            if (hwnd)
                WinSetAlwaysOnTop(-1, "ahk_id " hwnd)
        case "clip_history": ShowClipHistory()
        case "custom_key":
            combo := (key != "") ? cfg[key "_Keys"] : ""
            if (combo != "")
                Send(HotkeyToSend(combo))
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
    global cfg, Paused, KeyList, FKeys
    capsIdle := (cfg["CapsTap"] = "original"
        && (cfg["CapsDouble"] = "original" || cfg["CapsDouble"] = "disabled")
        && (cfg["CapsHold"] = "original" || cfg["CapsHold"] = "disabled"))
    Hotkey("$*CapsLock", CapsHandler, (!Paused && !capsIdle) ? "On" : "Off")
    global registeredClipHotkey
    if (registeredClipHotkey != "" && registeredClipHotkey != cfg["ClipHotkey"])
        try Hotkey(registeredClipHotkey, "Off")
    registeredClipHotkey := cfg["ClipHotkey"]
    if (registeredClipHotkey != "")
        try Hotkey(registeredClipHotkey, (*) => ShowClipHistory()
            , (!Paused && cfg["ClipEnabled"]) ? "On" : "Off")
    for key in KeyList {
        active := (!Paused && cfg[key] != "original")
        Hotkey(key, MakeKeyHandler(key), active ? "On" : "Off")
    }
    for prefix, mod in Map("Ctrl", "^", "Alt", "!") {
        for key in FKeys {
            lk := prefix key
            active := (!Paused && cfg[lk] != "original")
            Hotkey("$" mod key, MakeKeyHandler(lk), active ? "On" : "Off")
        }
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
    global settingsGui, guiCtrls, cfg, KeyList, FKeys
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

    ; CapsLock 三段一列，標籤在下拉上方不與語言列重疊
    ; CapsLock row; labels above dropdowns, clear of the language row
    g.AddText("x105 y42 w140", L("tap"))
    g.AddText("x250 y42 w140", L("double"))
    g.AddText("x395 y42 w150", L("hold"))
    y := 62
    g.AddText("x10 y" y " w90", "CapsLock")
    guiCtrls["CapsTap"] := g.AddDropDownList("x105 y" (y - 3) " w140", LabelsFor(TapIds))
    guiCtrls["CapsDouble"] := g.AddDropDownList("x250 y" (y - 3) " w140", LabelsFor(TapIds))
    guiCtrls["CapsHold"] := g.AddDropDownList("x395 y" (y - 3) " w150", LabelsFor(HoldIds))
    y += 36

    ; F1–F6 左欄、F7–F12 右欄靠左收窄 / F1-F6 left, F7-F12 right, compact
    for i, key in FKeys {
        colX := (i <= 6) ? 10 : 360
        rowY := y + Mod(i - 1, 6) * 28
        g.AddText("x" colX " y" rowY " w45", key)
        guiCtrls[key] := g.AddDropDownList("x" (colX + 45) " y" (rowY - 3) " w130", LabelsFor(FKeyIds))
        guiCtrls[key].OnEvent("Change", MakeLaunchHandler(key))
        pathCtrl := g.AddText("x" (colX + 180) " y" rowY " w155 cGray", "")
        pathCtrl.OnEvent("Click", MakePickHandler(key))
        guiCtrls[key "Path"] := pathCtrl
    }
    y += 6 * 28 + 6

    ; 滑鼠三鍵一列 / mouse buttons in one row
    mouseKeys := ["MButton", "XButton1", "XButton2"]
    mouseLabels := [L("middle"), L("side1"), L("side2")]
    for i, key in mouseKeys {
        colX := 10 + (i - 1) * 235
        g.AddText("x" colX " y" y " w75", mouseLabels[i])
        guiCtrls[key] := g.AddDropDownList("x" (colX + 80) " y" (y - 3) " w130", LabelsFor(ActionIds))
    }
    y += 36

    guiCtrls["ClipEnabled"] := g.AddCheckBox("x10 y" y " w170", L("clipEnable"))
    guiCtrls["AutoStart"] := g.AddCheckBox("x185 y" y " w150", L("autoStart"))
    g.AddText("x345 y" y " w80", L("doubleMs"))
    guiCtrls["DoubleMs"] := g.AddEdit("x430 y" (y - 3) " w55 Number")
    g.AddText("x490 y" y " w25", "ms")
    g.AddText("x520 y" y " w80", L("holdMs"))
    guiCtrls["HoldMs"] := g.AddEdit("x605 y" (y - 3) " w55 Number")
    g.AddText("x665 y" y " w25", "ms")
    y += 34
    g.AddText("x10 y" y " w130", L("clipHotkey"))
    guiCtrls["ClipHotkey"] := g.AddHotkey("x145 y" (y - 3) " w150")
    g.AddText("x305 y" y " w380 cGray", L("clipHotkeyHint"))
    y += 34
    g.AddText("x10 y" y " w130", L("clipMax"))
    guiCtrls["ClipMax"] := g.AddEdit("x145 y" (y - 3) " w60 Number")
    g.AddText("x230 y" y " w110", L("pinPos"))
    guiCtrls["PinPos"] := g.AddDropDownList("x345 y" (y - 3) " w160"
        , [L("pinPosStart"), L("pinPosMiddle"), L("pinPosEnd")])
    btnPins := g.AddButton("x520 y" (y - 3) " w170 h26", L("clipPins"))
    btnPins.OnEvent("Click", ShowPinManager)
    y += 34
    g.AddText("x10 y" y " w460 cGray", L("reminder"))
    btnLayers := g.AddButton("x480 y" (y - 3) " w210 h26", L("layers"))
    btnLayers.OnEvent("Click", ShowLayerSettings)
    y += 34
    btnApply := g.AddButton("x230 y" y " w110 h32 Default", L("apply"))
    btnApply.OnEvent("Click", ApplySettings)
    btnPreset := g.AddButton("x350 y" y " w100 h32", L("preset"))
    btnPreset.OnEvent("Click", (*) => LoadPreset(false))
    btnReset := g.AddButton("x460 y" y " w100 h32", L("reset"))
    btnReset.OnEvent("Click", (*) => LoadPreset(true))
    btnClose := g.AddButton("x570 y" y " w100 h32", L("close"))
    btnClose.OnEvent("Click", CloseSettings)

    g.OnEvent("Close", OnSettingsClose)
    settingsGui := g
    RefreshControls()
    g.Show("w700")
}

RefreshControls() {
    global guiCtrls, cfg, KeyList, TapIds, HoldIds, ActionIds, FKeyIds
    guiCtrls["CapsTap"].Choose(IndexOf(TapIds, cfg["CapsTap"]))
    guiCtrls["CapsDouble"].Choose(IndexOf(TapIds, cfg["CapsDouble"]))
    guiCtrls["CapsHold"].Choose(IndexOf(HoldIds, cfg["CapsHold"]))
    guiCtrls["ClipEnabled"].Value := cfg["ClipEnabled"]
    guiCtrls["AutoStart"].Value := cfg["AutoStart"]
    guiCtrls["ClipHotkey"].Value := cfg["ClipHotkey"]
    guiCtrls["ClipMax"].Value := cfg["ClipMax"]
    guiCtrls["PinPos"].Choose(cfg["PinPos"] = "middle" ? 2 : cfg["PinPos"] = "end" ? 3 : 1)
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
    cfg["ClipEnabled"] := guiCtrls["ClipEnabled"].Value
    cfg["AutoStart"] := guiCtrls["AutoStart"].Value
    cfg["ClipHotkey"] := NormalizeHotkey(guiCtrls["ClipHotkey"].Value)
    cfg["ClipMax"] := Max(1, Min(30, Integer(guiCtrls["ClipMax"].Value = "" ? 10 : guiCtrls["ClipMax"].Value)))
    cfg["PinPos"] := ["start", "middle", "end"][guiCtrls["PinPos"].Value]
    while (clipHistory.Length > cfg["ClipMax"])
        clipHistory.Pop()
    cfg["DoubleMs"] := ClampMs(guiCtrls["DoubleMs"].Value, 300)
    cfg["HoldMs"] := ClampMs(guiCtrls["HoldMs"].Value, 250)
    for key in KeyList
        cfg[key] := (IsFKey(key) ? FKeyIds : ActionIds)[Max(1, guiCtrls[key].Value)]
}

; 選「啟動程式…」時跳檔案選擇；取消且沒選過程式就退回維持原功能
; Picking "Launch program..." opens a file dialog; cancelling with no
; program chosen yet reverts the dropdown to Original function.
MakeLaunchHandler(key, ctrls := "") {
    return (ctrl, *) => OnLaunchSelected(key, ctrl, ctrls)
}

MakePickHandler(key, ctrls := "") {
    return (*) => OnPathLabelClick(key, ctrls)
}

; 只有該鍵已選「啟動程式…」時，點路徑文字才重選；其他動作點了沒反應
; Clicking the path text re-picks only when the key is set to launch.
OnPathLabelClick(key, ctrls := "") {
    global guiCtrls, FKeyIds
    if (ctrls = "")
        ctrls := guiCtrls
    action := FKeyIds[Max(1, ctrls[key].Value)]
    if (action = "launch")
        PickLaunchProgram(key, ctrls)
    else if (action = "custom_key")
        EditCustomKey(key, ctrls)
}

; 把快捷鍵欄位格式（^+Esc）轉成 Send 格式（^+{Esc}）
; Convert hotkey-control format (^+Esc) to Send format (^+{Esc}).
HotkeyToSend(combo) {
    if RegExMatch(combo, "^([#^!+]*)(.+)$", &m)
        return m[1] (StrLen(m[2]) > 1 ? "{" m[2] "}" : m[2])
    return combo
}

; 系統組合鍵（Ctrl+Shift+Esc、Alt+Tab 等）按下去就被 Windows 攔走，
; 快捷鍵欄位抓不到，所以改用勾選修飾鍵＋選按鍵的方式組。
; System combos are intercepted by Windows, so build the combo from
; modifier checkboxes plus a key dropdown instead of capturing.
EditCustomKey(key, ctrls := "") {
    global cfg
    combo := cfg[key "_Keys"]
    g := Gui(, L("customTitle") " (" key ")")
    g.SetFont("s10", "Microsoft JhengHei")
    cbCtrl := g.AddCheckBox("x10 y13 w70", "Ctrl")
    cbShift := g.AddCheckBox("x85 y13 w70", "Shift")
    cbAlt := g.AddCheckBox("x160 y13 w60", "Alt")
    cbWin := g.AddCheckBox("x225 y13 w60", "Win")
    cbCtrl.Value := InStr(combo, "^") ? 1 : 0
    cbShift.Value := InStr(combo, "+") ? 1 : 0
    cbAlt.Value := InStr(combo, "!") ? 1 : 0
    cbWin.Value := InStr(combo, "#") ? 1 : 0
    keys := ["Esc", "Tab", "Del", "Backspace", "Enter", "Space"
        , "Home", "End", "PgUp", "PgDn", "Up", "Down", "Left", "Right"
        , "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12"
        , "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m"
        , "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"
        , "0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
    ddl := g.AddDropDownList("x10 y45 w200", keys)
    mainKey := RegExReplace(combo, "[#^!+]", "")
    idx := IndexOf(keys, mainKey)
    ddl.Choose(idx ? idx : 1)
    btnOk := g.AddButton("x10 y85 w90 h28 Default", "OK")
    btnOk.OnEvent("Click", (*) => SaveCustomKey(g, cbCtrl, cbShift, cbAlt, cbWin, ddl, key, ctrls))
    btnCancel := g.AddButton("x110 y85 w90 h28", L("close"))
    btnCancel.OnEvent("Click", (*) => g.Destroy())
    g.Show()
}

SaveCustomKey(g, cbCtrl, cbShift, cbAlt, cbWin, ddl, key, ctrls := "") {
    global cfg, guiCtrls, FKeyIds
    if (ctrls = "")
        ctrls := guiCtrls
    combo := (cbCtrl.Value ? "^" : "") (cbShift.Value ? "+" : "")
        . (cbAlt.Value ? "!" : "") (cbWin.Value ? "#" : "") ddl.Text
    cfg[key "_Keys"] := combo
    ctrls[key].Choose(IndexOf(FKeyIds, "custom_key"))
    UpdatePathLabel(key, ctrls)
    g.Destroy()
}

OnLaunchSelected(key, ctrl, ctrls := "") {
    global FKeyIds, cfg, guiCtrls
    if (ctrls = "")
        ctrls := guiCtrls
    action := FKeyIds[Max(1, ctrl.Value)]
    if (action = "custom_key") {
        EditCustomKey(key, ctrls)
        UpdatePathLabel(key, ctrls)
        return
    }
    if (action != "launch") {
        UpdatePathLabel(key, ctrls)
        return
    }
    if (!PickLaunchProgram(key, ctrls) && cfg[key "_Path"] = "")
        ctrl.Choose(1)  ; 取消且沒選過，退回維持原功能 / cancelled, revert
    UpdatePathLabel(key, ctrls)
}

PickLaunchProgram(key, ctrls := "") {
    global cfg, guiCtrls, FKeyIds
    if (ctrls = "")
        ctrls := guiCtrls
    startDir := ""
    if (cfg[key "_Path"] != "")
        SplitPath(cfg[key "_Path"], , &startDir)
    picked := FileSelect(3, startDir, L("launchPick") " (" key ")"
        , "Programs (*.exe; *.bat; *.cmd; *.lnk; *.vbs)")
    if (picked = "")
        return false
    cfg[key "_Path"] := picked
    ctrls[key].Choose(IndexOf(FKeyIds, "launch"))
    UpdatePathLabel(key, ctrls)
    return true
}

UpdatePathLabel(key, ctrls := "") {
    global cfg, guiCtrls, FKeyIds
    if (ctrls = "")
        ctrls := guiCtrls
    if (!ctrls.Has(key "Path"))
        return
    action := FKeyIds[Max(1, ctrls[key].Value)]
    if (action = "launch")
        ctrls[key "Path"].Text := (cfg[key "_Path"] = "") ? L("launchNone") : cfg[key "_Path"]
    else if (action = "custom_key")
        ctrls[key "Path"].Text := (cfg[key "_Keys"] = "") ? L("customNone") : cfg[key "_Keys"]
    else
        ctrls[key "Path"].Text := "—"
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

; 開機自動啟動：啟動資料夾捷徑，取消時移除
; Start with Windows via a Startup-folder shortcut; removed when off.
SyncAutoStart() {
    global cfg
    link := A_Startup "\FKeyStudio.lnk"
    if (cfg["AutoStart"]) {
        try FileCreateShortcut(A_ScriptFullPath, link, A_ScriptDir)
    } else {
        try FileDelete(link)
    }
}

ApplySettings(*) {
    ReadControls()
    SaveCfg()
    SyncAutoStart()
    ApplyHotkeys()
    ShowNotice(L("applied"))
    CloseSettings()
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
    lang := cfg["Language"]  ; 預設／還原不改語言與剪貼簿開關
    clipOn := cfg["ClipEnabled"]
    clipHotkeySaved := cfg["ClipHotkey"]
    clipMaxSaved := cfg["ClipMax"]
    pinPosSaved := cfg["PinPos"]
    autoStartSaved := cfg["AutoStart"]  ; preset & reset keep language and clipboard switch
    cfg := DefaultCfg()
    cfg["Language"] := lang
    cfg["ClipEnabled"] := clipOn
    cfg["ClipHotkey"] := clipHotkeySaved
    cfg["ClipMax"] := clipMaxSaved
    cfg["PinPos"] := pinPosSaved
    cfg["AutoStart"] := autoStartSaved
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


; ---------- 進階層：Ctrl+F／Alt+F / Advanced layers ----------
layerGui := ""
layerCtrls := ""

ShowLayerSettings(*) {
    global layerGui, layerCtrls, cfg, FKeys, FKeyIds
    if (layerGui != "") {
        layerGui.Show()
        return
    }
    g := Gui(, L("layerTitle"))
    g.SetFont("s10", "Microsoft JhengHei")
    layerCtrls := Map()
    for col, prefix in ["Ctrl", "Alt"] {
        colX := (col = 1) ? 10 : 380
        for i, key in FKeys {
            lk := prefix key
            rowY := 13 + (i - 1) * 28
            g.AddText("x" colX " y" rowY " w65", prefix "+" key)
            layerCtrls[lk] := g.AddDropDownList("x" (colX + 70) " y" (rowY - 3) " w140", LabelsFor(FKeyIds))
            layerCtrls[lk].Choose(IndexOf(FKeyIds, cfg[lk]))
            layerCtrls[lk].OnEvent("Change", MakeLaunchHandler(lk, layerCtrls))
            pathCtrl := g.AddText("x" (colX + 215) " y" rowY " w150 cGray", "")
            pathCtrl.OnEvent("Click", MakePickHandler(lk, layerCtrls))
            layerCtrls[lk "Path"] := pathCtrl
            UpdatePathLabel(lk, layerCtrls)
        }
    }
    btnApply := g.AddButton("x480 y355 w120 h32 Default", L("applyClose"))
    btnApply.OnEvent("Click", ApplyLayerSettings)
    btnClose := g.AddButton("x610 y355 w100 h32", L("close"))
    btnClose.OnEvent("Click", CloseLayerSettings)
    g.OnEvent("Close", CloseLayerSettings)
    layerGui := g
    g.Show("w750")
}

ApplyLayerSettings(*) {
    global layerCtrls, cfg, FKeys, FKeyIds
    for prefix in ["Ctrl", "Alt"] {
        for key in FKeys {
            lk := prefix key
            cfg[lk] := FKeyIds[Max(1, layerCtrls[lk].Value)]
        }
    }
    SaveCfg()
    ApplyHotkeys()
    ShowNotice(L("applied"))
    CloseLayerSettings()
}

CloseLayerSettings(*) {
    global layerGui
    g := layerGui
    layerGui := ""
    if (g != "")
        g.Destroy()
}

; ---------- 剪貼簿歷史 / Clipboard history ----------
; 只記錄文字、筆數可設定（預設 10、最多 30）、只放記憶體；常用字串存 ini [Clipboard] Pin1..PinN
; Text only, memory-only; pinned strings live in the ini.
clipHistory := []
clipPins := []
clipGui := ""
clipPrevWin := 0
clipListBox := ""
clipListHwnd := 0
clipDisplay := []
clipSearch := ""
clipIgnoreNext := false
registeredClipHotkey := ""
pinGui := ""

LoadPins() {
    global clipPins, IniFile
    clipPins := []
    Loop 50 {
        v := IniRead(IniFile, "Clipboard", "Pin" A_Index, "")
        if (v = "")
            break
        clipPins.Push(v)
    }
}

SavePins() {
    global clipPins, IniFile
    Loop 50
        IniDelete(IniFile, "Clipboard", "Pin" A_Index)
    for i, v in clipPins
        IniWrite(v, IniFile, "Clipboard", "Pin" i)
}

OnClipChange(dataType) {
    global cfg, clipHistory, clipIgnoreNext
    if (!cfg["ClipEnabled"] || dataType != 1)  ; 1 = 文字 / text
        return
    if (clipIgnoreNext) {
        clipIgnoreNext := false
        return
    }
    text := A_Clipboard
    if (Trim(text) = "")
        return
    for i, item in clipHistory {
        if (item = text) {
            clipHistory.RemoveAt(i)
            break
        }
    }
    clipHistory.InsertAt(1, text)
    while (clipHistory.Length > cfg["ClipMax"])
        clipHistory.Pop()
}

ClipPreview(text) {
    s := StrReplace(StrReplace(text, "`r`n", " "), "`n", " ")
    s := StrReplace(s, "`t", " ")
    return (StrLen(s) > 80) ? SubStr(s, 1, 80) "…" : s
}

BuildClipItems(filter := "") {
    global clipHistory, clipPins, cfg, clipDisplay
    ; 依設定排常用字串位置：開頭／中間（歷史第 10 筆後）／結尾
    ; Pinned strings at start / middle (after 10th history item) / end
    clipDisplay := []
    items := []
    pinSet := Map()
    for v in clipPins
        pinSet[v] := true
    ; 歷史裡已是最愛的略過，避免同一筆出現兩次
    ; Skip history items that are pinned, so each appears once.
    hist := []
    for v in clipHistory {
        if (!pinSet.Has(v))
            hist.Push(v)
    }
    if (cfg["PinPos"] = "start") {
        for v in clipPins
            clipDisplay.Push(v)
        for v in hist
            clipDisplay.Push(v)
    } else if (cfg["PinPos"] = "end") {
        for v in hist
            clipDisplay.Push(v)
        for v in clipPins
            clipDisplay.Push(v)
    } else {
        for i, v in hist {
            clipDisplay.Push(v)
            if (i = 10) {
                for pv in clipPins
                    clipDisplay.Push(pv)
            }
        }
        if (hist.Length < 10) {
            for pv in clipPins
                clipDisplay.Push(pv)
        }
    }
    if (filter != "") {
        filtered := []
        for v in clipDisplay {
            if InStr(v, filter)
                filtered.Push(v)
        }
        clipDisplay := filtered
    }
    for i, v in clipDisplay {
        num := (i <= 9) ? i ". " : (i = 10) ? "0. " : "    "
        items.Push(num (pinSet.Has(v) ? "★ " : "") ClipPreview(v))
    }
    return items
}

ToggleFavorite(idx, add) {
    global clipDisplay, clipPins, clipListBox
    if (idx < 1 || idx > clipDisplay.Length)
        return
    text := clipDisplay[idx]
    found := 0
    for i, v in clipPins {
        if (v = text) {
            found := i
            break
        }
    }
    if (add && !found)
        clipPins.Push(text)
    else if (!add && found) {
        clipPins.RemoveAt(found)
        ; 移除最愛後仍留在清單：不在歷史裡就補進歷史最前面
        ; Removing a favorite keeps it in the list via history.
        global clipHistory
        inHist := false
        for v in clipHistory {
            if (v = text) {
                inHist := true
                break
            }
        }
        if (!inHist)
            clipHistory.InsertAt(1, text)
    } else
        return  ; 已是最愛再加、或不是最愛卻移除：不動作
    SavePins()
    if (clipListBox != "") {
        items := BuildClipItems()
        clipListBox.Delete()
        clipListBox.Add(items.Length ? items : [L("clipEmpty")])
        clipListBox.Choose(Min(idx, Max(1, items.Length)))
        clipListBox.Focus()
    }
}

; 清單有焦點時才啟用 F/U/D/數字鍵，搜尋框打字不受影響
; F/U/D/number keys only while the list is focused, not while typing search.
ClipListFocused(*) {
    global clipGui, clipListBox
    return (clipGui != "" && clipListBox != "" && clipListBox.Focused)
}

ClipSearchFocused(*) {
    global clipGui, clipSearch
    if (clipGui = "" || clipSearch = "")
        return false
    try
        return clipSearch.Focused
    catch
        return false
}

RefreshClipSearch(lb, search) {
    items := BuildClipItems(search.Value)
    lb.Delete()
    lb.Add(items.Length ? items : [L("clipEmpty")])
    lb.Choose(1)
}

ShowClipHistory() {
    global clipGui, clipHistory, clipPins, clipPrevWin, cfg, clipListBox, clipListHwnd, clipDisplay, clipSearch
    if (!cfg["ClipEnabled"])
        return
    if (clipGui != "") {
        clipGui.Show()
        return
    }
    clipPrevWin := WinExist("A")
    items := BuildClipItems()
    if (items.Length = 0)
        items.Push(L("clipEmpty"))
    g := Gui(, L("clipTitle"))
    g.SetFont("s11", "Microsoft JhengHei")
    search := g.AddEdit("w560")
    clipSearch := search
    search.OnEvent("Change", (*) => RefreshClipSearch(lb, search))
    lb := g.AddListBox("w560 r24", items)
    lb.Choose(1)
    clipListBox := lb
    clipListHwnd := lb.Hwnd
    btn := g.AddButton("Default w0 h0", "")
    btn.OnEvent("Click", (*) => PasteClipSelection(lb))
    g.OnEvent("Escape", (*) => CloseClipHistory())
    g.OnEvent("Close", (*) => CloseClipHistory())
    clipGui := g
    HotIf(ClipListFocused)
    Hotkey("/", (*) => search.Focus(), "On")
    Hotkey("f", (*) => ToggleFavorite(lb.Value, true), "On")
    Hotkey("u", (*) => ToggleFavorite(lb.Value, false), "On")
    Hotkey("d", (*) => DeleteClipItem(lb.Value), "On")
    Hotkey("Del", (*) => DeleteClipItem(lb.Value), "On")
    Hotkey("q", (*) => PasteClipSelection(lb, 1), "On")
    Loop 9
        Hotkey(String(A_Index), MakeNumberPaste(lb, A_Index), "On")
    Hotkey("0", (*) => PasteClipSelection(lb, 10), "On")
    HotIf()
    ; 搜尋框按 ↓ 回到清單，再用數字鍵／F／D
    ; Down arrow in the search box returns focus to the list.
    HotIf(ClipSearchFocused)
    Hotkey("Down", (*) => lb.Focus(), "On")
    HotIf()
    g.Show()
    lb.Focus()
}

; 滑鼠點一下清單就貼上（鍵盤上下選不會觸發）
; Single mouse click pastes; keyboard navigation does not.
OnClipListClick(wParam, lParam, msg, hwnd) {
    global clipListBox, clipListHwnd
    if (hwnd != clipListHwnd || clipListBox = "")
        return
    result := SendMessage(0x01A9, 0, lParam, , "ahk_id " hwnd)
    if (result & 0x10000)
        return  ; 點到空白處不貼上 / clicking empty area does not paste
    idx := (result & 0xFFFF) + 1
    SetTimer(() => PasteClipSelection(clipListBox, idx), -10)
}

; 右鍵點某筆：加入最愛（常用字串）；D 移除
; Right-click adds a favorite (pinned string); D removes it.
OnClipListRightClick(wParam, lParam, msg, hwnd) {
    global clipListHwnd
    if (hwnd != clipListHwnd)
        return
    ; LB_ITEMFROMPOINT: 由座標找項目 / item index from point
    result := SendMessage(0x01A9, 0, lParam, , "ahk_id " hwnd)
    idx := result & 0xFFFF
    if (!(result & 0x10000))
        ToggleFavorite(idx + 1, true)
}

; 滑鼠滑到哪，光棒跟到哪，方便按 F／D
; Selection follows the mouse, handy for F/D.
OnClipListHover(wParam, lParam, msg, hwnd) {
    global clipListHwnd, clipListBox
    if (hwnd != clipListHwnd || clipListBox = "")
        return
    result := SendMessage(0x01A9, 0, lParam, , "ahk_id " hwnd)
    if (result & 0x10000)
        return
    idx := (result & 0xFFFF) + 1
    if (idx != clipListBox.Value)
        clipListBox.Choose(idx)
}

; 點其他視窗（失去焦點）自動關閉清單
; Clicking another window closes the list.
OnClipGuiActivate(wParam, lParam, msg, hwnd) {
    global clipGui
    if (clipGui != "" && hwnd = clipGui.Hwnd && (wParam & 0xFFFF) = 0)
        SetTimer(CloseClipHistory, -10)
}

CloseClipHistory() {
    global clipGui, clipListBox, clipListHwnd, clipSearch
    clipListBox := ""
    clipListHwnd := 0
    clipSearch := ""
    if (clipGui != "") {
        clipGui.Destroy()
        clipGui := ""
    }
}

MakeNumberPaste(lb, n) {
    return (*) => PasteClipSelection(lb, n)
}

; D／Del：刪除歷史（最愛要先 U 移除最愛才能刪）
; D/Del deletes history; favorites need U first.
DeleteClipItem(idx) {
    global clipDisplay, clipPins, clipHistory, clipListBox
    if (idx < 1 || idx > clipDisplay.Length)
        return
    text := clipDisplay[idx]
    for v in clipPins {
        if (v = text)
            return  ; 最愛不能直接刪，先 U 移除最愛再 D
    }              ; Favorites: press U first, then D.
    for i, v in clipHistory {
        if (v = text) {
            clipHistory.RemoveAt(i)
            break
        }
    }
    SavePins()
    if (clipListBox != "") {
        items := BuildClipItems()
        clipListBox.Delete()
        clipListBox.Add(items.Length ? items : [L("clipEmpty")])
        clipListBox.Choose(Min(idx, Max(1, items.Length)))
        clipListBox.Focus()
    }
}

PasteClipSelection(lb, idx := 0) {
    global clipHistory, clipPins, clipPrevWin, clipIgnoreNext, clipDisplay
    if (idx = 0)
        idx := lb.Value
    if (idx < 1)
        return
    if (idx > clipDisplay.Length)
        return  ; 空清單提示列 / empty-list placeholder
    text := clipDisplay[idx]
    CloseClipHistory()
    clipIgnoreNext := true
    A_Clipboard := text  ; 純文字，格式去除 / plain text, formatting stripped
    if (clipPrevWin && WinExist("ahk_id " clipPrevWin))
        WinActivate("ahk_id " clipPrevWin)
    Sleep(50)
    Send("^v")
}

; ---------- 常用字串管理 / Pinned strings manager ----------
ShowPinManager(*) {
    global pinGui, clipPins, pinAddBtn
    if (pinGui != "") {
        pinGui.Show()
        return
    }
    g := Gui(, L("pinTitle"))
    g.SetFont("s10", "Microsoft JhengHei")
    lb := g.AddListBox("x10 y10 w420 r10", clipPins)
    edit := g.AddEdit("x10 y+10 w420")
    lb.OnEvent("DoubleClick", (*) => EditPin(lb, edit))
    btnAdd := g.AddButton("x10 y+10 w100 h28", L("pinAdd"))
    pinAddBtn := btnAdd
    btnAdd.OnEvent("Click", (*) => AddPin(lb, edit))
    btnDel := g.AddButton("x120 y+-28 w100 h28", L("pinDelete"))
    btnDel.OnEvent("Click", (*) => DeletePin(lb))
    btnUp := g.AddButton("x230 y+-28 w70 h28", L("pinUp"))
    btnUp.OnEvent("Click", (*) => MovePin(lb, -1))
    btnDown := g.AddButton("x310 y+-28 w70 h28", L("pinDown"))
    btnDown.OnEvent("Click", (*) => MovePin(lb, 1))
    btnClose := g.AddButton("x390 y+-28 w40 h28 Default", L("close"))
    btnClose.OnEvent("Click", (*) => ClosePinManager())
    g.OnEvent("Close", (*) => ClosePinManager())
    pinGui := g
    g.Show()
}

pinEditIdx := 0
pinAddBtn := ""

; 雙擊最愛帶到輸入框編輯，新增鈕變更新
; Double-click a favorite to edit it; Add becomes update.
EditPin(lb, edit) {
    global clipPins, pinEditIdx, pinAddBtn
    if (lb.Value < 1)
        return
    pinEditIdx := lb.Value
    edit.Value := clipPins[pinEditIdx]
    if (pinAddBtn != "")
        pinAddBtn.Text := L("pinConfirm")
    edit.Focus()
    ; 游標放結尾不全選，打字不會整段取代
    ; Caret at end without selecting all.
    SendMessage(0x00B1, StrLen(edit.Value), StrLen(edit.Value), , "ahk_id " edit.Hwnd)
}

AddPin(lb, edit) {
    global clipPins, pinEditIdx, pinAddBtn
    v := Trim(edit.Value)
    if (v = "")
        return
    if (pinEditIdx >= 1 && pinEditIdx <= clipPins.Length) {
        clipPins[pinEditIdx] := v
        lb.Delete()
        lb.Add(clipPins)
        lb.Choose(pinEditIdx)
        pinEditIdx := 0
    } else {
        clipPins.Push(v)
        lb.Add([v])
    }
    edit.Value := ""
    if (pinAddBtn != "")
        pinAddBtn.Text := L("pinAdd")
    SavePins()
}

; 上移／下移最愛順序，立即存檔
; Move a favorite up/down; saved immediately.
MovePin(lb, dir) {
    global clipPins
    idx := lb.Value
    target := idx + dir
    if (idx < 1 || target < 1 || target > clipPins.Length)
        return
    tmp := clipPins[idx]
    clipPins[idx] := clipPins[target]
    clipPins[target] := tmp
    lb.Delete()
    lb.Add(clipPins)
    lb.Choose(target)
    lb.Focus()
    SavePins()
}

DeletePin(lb) {
    global clipPins
    if (lb.Value < 1)
        return
    clipPins.RemoveAt(lb.Value)
    lb.Delete(lb.Value)
    SavePins()
}

ClosePinManager() {
    global pinGui, pinEditIdx, pinAddBtn
    pinEditIdx := 0
    pinAddBtn := ""
    if (pinGui != "") {
        pinGui.Destroy()
        pinGui := ""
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
    if (Paused) {
        A_TrayMenu.Check(L("pause"))
        try TraySetIcon("shell32.dll", 110)  ; 禁止符號圖示 / no-entry icon
        A_IconTip := L("trayTip") " (" L("paused") ")"
    } else {
        A_TrayMenu.Uncheck(L("pause"))
        TraySetIcon("*")  ; 還原預設圖示 / restore default icon
        A_IconTip := L("trayTip")
    }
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
LoadPins()
OnClipboardChange(OnClipChange)
OnMessage(0x0202, OnClipListClick)  ; WM_LBUTTONUP
OnMessage(0x0205, OnClipListRightClick)  ; WM_RBUTTONUP
OnMessage(0x0200, OnClipListHover)  ; WM_MOUSEMOVE
OnMessage(0x0006, OnClipGuiActivate)  ; WM_ACTIVATE
BuildTrayMenu()
ApplyHotkeys()
if (firstRun)
    ShowSettings()
