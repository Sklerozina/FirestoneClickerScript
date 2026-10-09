Class SettingsGui {
    static gui := ""
    static gctl := Map()
    static fctl := Map()
    static ctl := Map()
    static alchemy := []
    static sections := []
    static last_section := ""
    static loading := false
    static map_items := []
    static mode_values := ["", "x1", "max"]
    static mode_labels := ["(не менять)", "x1", "max"]
    static chaos_values := [0, 1, 2]
    static chaos_labels := ["0 — выключено", "1 — полностью (дейлик)", "2 — быстро (один клик)"]
    static mission_types := ["shadows", "titans", "monster", "sea", "dragon", "scout", "adventure", "war"]

    static Show() {
        first := !IsObject(this.gui)

        if first
            this.Build()

        this.Refresh()

        if first
            this.gui.Show("w835 h765")
        else
            this.gui.Show()
    }

    static OnClose(g, *) {
        g.Hide()
        return true
    }

    static Build() {
        g := Gui(, "Настройки — Firestone Clicker " AppVersion)
        g.SetFont("s9")

        tab := g.Add("Tab3", "x10 y10 w800 h700", ["Общие", "Игра", "Действия"])
        this.ctl['tab'] := tab

        tab.UseTab(1)
        this.BuildGeneral(g)

        tab.UseTab(2)
        this.BuildGame(g)

        tab.UseTab(3)
        this.BuildActions(g)

        tab.UseTab()

        g.OnEvent("Close", ObjBindMethod(this, "OnClose"))
        this.gui := g
    }

    static BuildGeneral(g) {
        g.Add("GroupBox", "x20 y45 w520 h235", "[GENERAL]")
        this.Labeled(g, "GENERAL", "BOT_TOKEN", "text", "BOT_TOKEN:", 35, 75, 130, 73, 390)
        this.Labeled(g, "GENERAL", "TELEGRAM_CHAT_ID", "text", "TELEGRAM_CHAT_ID:", 35, 105, 160, 103, 360)
        this.Labeled(g, "GENERAL", "PROXY_IP", "text", "PROXY_IP:", 35, 135, 130, 133, 200)
        this.Labeled(g, "GENERAL", "PROXY_PORT", "text", "PROXY_PORT:", 35, 165, 130, 163, 100)
        this.AddCheck(g, "GENERAL", "debug", "Вести логи действий (debug)", 35, 200, 480)
        this.AddCheck(g, "GENERAL", "show_gui_on_start", "Показывать это окно настроек при запуске скрипта", 35, 230, 480)

        g.Add("GroupBox", "x20 y295 w520 h90", "[GLOBAL]")
        this.AddCheck(g, "GLOBAL", "EVENT_MODE", "Режим событий (EVENT_MODE)", 35, 325, 480)
        g.Add("Text", "x35 y355 w490", "То же, что пункт «Режим событий» в меню по правому клику.")

        g.Add("Text", "x20 y405 w520", "Изменения сохраняются в settings.ini сразу же.")
    }

    static BuildGame(g) {
        g.Add("Text", "x20 y48", "Игра:")
        combo := g.Add("ComboBox", "x65 y45 w440")
        this.ctl['combo'] := combo
        combo.OnEvent("Change", ObjBindMethod(this, "OnSectionChange"))

        g.Add("GroupBox", "x20 y80 w380 h150", "Основное")
        this.Labeled(g, "GAME", "name", "text", "Название:", 32, 108, 120, 106, 265)
        this.Labeled(g, "GAME", "run_string", "text", "Строка запуска:", 32, 136, 145, 134, 240)
        this.AddCheck(g, "GAME", "autorun_if_notfound", "Автозапуск, если окно не найдено", 32, 164, 350)
        this.Labeled(g, "GAME", "auto_restart_every_hours", "num", "Автоперезапуск, ч (0 = выкл):", 32, 194, 220, 192, 60)

        g.Add("GroupBox", "x20 y238 w380 h175", "Герои и алхимия")
        this.Labeled(g, "GAME", "lvlup_priority", "text", "Приоритет прокачки (1-7):", 32, 268, 210, 266, 70)
        this.Labeled(g, "GAME", "lvlup_normal_mode", "ddl", "Режим обычный:", 32, 296, 145, 294, 130, this.mode_values, this.mode_labels)
        this.Labeled(g, "GAME", "lvlup_prestige_mode", "ddl", "Режим престижа:", 32, 324, 145, 322, 130, this.mode_values, this.mode_labels)
        g.Add("Text", "x32 y356", "Алхимия:")
        this.alchemy := [
            g.Add("CheckBox", "x100 y354", "Кровь"),
            g.Add("CheckBox", "x170 y354", "Пыль"),
            g.Add("CheckBox", "x240 y354", "Монеты")
        ]
        for c in this.alchemy
            c.OnEvent("Click", ObjBindMethod(this, "OnAlchemy", c))

        g.Add("GroupBox", "x20 y421 w380 h280", "Приоритеты")
        g.Add("Text", "x32 y449", "Благословения Оракула (1-12 через запятую, 0 = нет):")
        this.AddInput(g, "GAME", "oracle_blessings_priority", "text", 32, 469, 220)
        g.Add("Text", "x32 y499", "Миссии на карте (сверху вниз):")
        maplb := g.Add("ListBox", "x32 y519 w230 r8")
        this.ctl['maplb'] := maplb
        btnUp := g.Add("Button", "x275 y519 w120 h28", "↑ Вверх")
        btnDown := g.Add("Button", "x275 y551 w120 h28", "↓ Вниз")
        btnUp.OnEvent("Click", ObjBindMethod(this, "MapMove", -1))
        btnDown.OnEvent("Click", ObjBindMethod(this, "MapMove", 1))
        g.Add("Text", "x275 y590 w120 h60", "Порядок обработки типов миссий на карте.")

        g.Add("GroupBox", "x415 y80 w385 h320", "Автоматизация")
        col1 := [
            ["Завершать квесты профиля", "auto_complete_quests"],
            ["Исследования в библиотеке", "auto_research"],
            ["Благословения Оракула", "auto_blessings"],
            ["Арена", "auto_arena"],
            ["Обмен пива на токены", "auto_tavern"],
            ["10 круток в таверне", "auto_tavern_daily_roll"],
            ["Почта", "auto_mailbox"],
            ["Кристалл гильдии", "auto_guild_crystal"]
        ]
        col2 := [
            ["События", "auto_events"],
            ["Святой урон стража", "auto_guard_holy_upgrade"],
            ["Обновление карты за гемы", "auto_map_refresh_gems"],
            ["Мини-игра со скарабеем", "auto_scarab_game"],
            ["Принудительный клик миссий", "force_click_map_missions"]
        ]
        y := 108
        for item in col1 {
            this.AddCheck(g, "GAME", item[2], item[1], 427, y, 180)
            y += 24
        }
        y := 108
        for item in col2 {
            this.AddCheck(g, "GAME", item[2], item[1], 610, y, 185)
            y += 24
        }
        this.Labeled(g, "GAME", "auto_enlightenment", "num", "Озарение стража (0 = выкл, кликов):", 427, 302, 690, 300, 70)
        this.Labeled(g, "GAME", "auto_chaos_rift", "ddl", "Хаотический разлом:", 427, 330, 570, 328, 215, this.chaos_values, this.chaos_labels)
        this.Labeled(g, "GAME", "screenshot_crystal", "num", "Скриншот кристалла, мин (0 = выкл):", 427, 358, 690, 356, 70)

        g.Add("GroupBox", "x415 y408 w385 h118", "Торговец и сундуки")
        this.AddCheck(g, "GAME", "auto_merchant", "Продавать свитки в Лавке редкостей", 427, 434, 360)
        this.Labeled(g, "GAME", "auto_merchant_sell_items", "text", "Продавать предметы (номера через запятую):", 427, 464, 690, 462, 100)
        this.AddCheck(g, "GAME", "open_boxes", "Открывать коробки в инвентаре (open_boxes)", 427, 492, 360)

        g.Add("GroupBox", "x415 y534 w385 h168", "Дейлики (технические)")
        col3 := [
            ["Арена", "daily_arena"],
            ["Таверна", "daily_tavern"],
            ["Журнал", "daily_magazine"],
            ["Лавка редкостей", "daily_merchant"]
        ]
        col4 := [
            ["Кристалл гильдии", "daily_crystal"],
            ["Хаотический разлом", "daily_chaos_rift"],
            ["Скарабей", "daily_scarab_free"]
        ]
        y := 560
        for item in col3 {
            this.AddCheck(g, "GAME", item[2], item[1], 427, y, 175)
            y += 22
        }
        y := 560
        for item in col4 {
            this.AddCheck(g, "GAME", item[2], item[1], 610, y, 185)
            y += 22
        }
        this.Labeled(g, "GAME", "daily_date", "ro", "Дата сброса:", 427, 652, 520, 650, 90)
        btnDailyDone := g.Add("Button", "x427 y676 w150 h24", "Пометить все дейлики")
        btnDailyReset := g.Add("Button", "x585 y676 w140 h24", "Сбросить дейлики")
        btnDailyDone.OnEvent("Click", ObjBindMethod(this, "DoAction", "daily_done"))
        btnDailyReset.OnEvent("Click", ObjBindMethod(this, "DoAction", "daily_reset"))
    }

    static BuildActions(g) {
        g.Add("Text", "x30 y50 w350", "Управление скриптом:")
        btnRun := g.Add("Button", "x30 y75 w220 h30", "Включить")
        btnRun.OnEvent("Click", ObjBindMethod(this, "DoAction", "run"))
        this.ctl['btnRun'] := btnRun

        cbPrestige := g.Add("CheckBox", "x30 y115 w300", "Режим престижа")
        cbPrestige.OnEvent("Click", ObjBindMethod(this, "DoAction", "prestige"))
        this.ctl['cbPrestige'] := cbPrestige

        cbEvents := g.Add("CheckBox", "x30 y145 w300", "Режим событий")
        cbEvents.OnEvent("Click", ObjBindMethod(this, "DoAction", "events_mode"))
        this.ctl['cbEvents'] := cbEvents

        g.Add("Text", "x30 y195 w350", "Действия в игре:")
        actions := [
            ["Проверить события", "act_events", 30, 220],
            ["Проверить почту", "act_mailbox", 240, 220],
            ["Прокачка стража", "act_guard", 30, 252],
            ["Прокачать героев", "act_heroes", 240, 252],
            ["Открыть сундуки", "act_bags", 30, 284],
            ["Сканировать цвета в сумках", "act_colors", 240, 284]
        ]
        for item in actions {
            b := g.Add("Button", "x" item[3] " y" item[4] " w200 h28", item[1])
            b.OnEvent("Click", ObjBindMethod(this, "DoAction", item[2]))
        }

        g.Add("Text", "x30 y340 w350", "Дейлики:")
        btnDone := g.Add("Button", "x30 y365 w300 h28", "Пометить все дейлики сделанными")
        btnDone.OnEvent("Click", ObjBindMethod(this, "DoAction", "daily_done"))
        btnReset := g.Add("Button", "x30 y397 w300 h28", "Сбросить дейлики (сделать все ещё раз)")
        btnReset.OnEvent("Click", ObjBindMethod(this, "DoAction", "daily_reset"))

        g.Add("Text", "x30 y450 w350", "Прочее:")
        btnLogs := g.Add("Button", "x30 y475 w300 h28", "Включить логи")
        btnLogs.OnEvent("Click", ObjBindMethod(this, "DoAction", "logs"))
        this.ctl['btnLogs'] := btnLogs
        btnReload := g.Add("Button", "x30 y507 w300 h28", "Перезапустить скрипт")
        btnReload.OnEvent("Click", ObjBindMethod(this, "DoAction", "reload"))

        g.Add("GroupBox", "x430 y45 w350 h180", "Состояние")
        g.Add("Text", "x445 y75 w320", "Скрипт:")
        status := g.Add("Text", "x445 y95 w320", "—")
        status.SetFont("s10 bold")
        this.ctl['status'] := status
        g.Add("Text", "x445 y130 w320 h80", "Кнопки действий повторяют пункты меню по правому клику. Действие выполняется для игры под курсором, а если курсор не над игрой — для первого найденного окна.")
    }

    static AddInput(g, section, key, type, x, y, w, values := "", labels := "") {
        if type == "ddl"
            c := g.Add("DropDownList", "x" x " y" y " w" w, labels)
        else if type == "ro"
            c := g.Add("Edit", "x" x " y" y " w" w " ReadOnly")
        else
            c := g.Add("Edit", "x" x " y" y " w" w)

        meta := {c: c, t: type, s: section}
        if type == "ddl"
            meta.v := values

        if section == "GAME"
            this.fctl[key] := meta
        else
            this.gctl[key] := meta

        c.OnEvent("Change", ObjBindMethod(this, "OnChange", section, key, type, c, meta))
        return c
    }

    static Labeled(g, section, key, type, label, lx, ly, x, y, w, values := "", labels := "") {
        if label != ""
            g.Add("Text", "x" lx " y" (ly + 2), label)
        return this.AddInput(g, section, key, type, x, y, w, values, labels)
    }

    static AddCheck(g, section, key, text, x, y, w) {
        c := g.Add("CheckBox", "x" x " y" y " w" w, text)

        meta := {c: c, t: "chk", s: section}
        if section == "GAME"
            this.fctl[key] := meta
        else
            this.gctl[key] := meta

        c.OnEvent("Click", ObjBindMethod(this, "OnChange", section, key, "chk", c, meta))
        return c
    }

    static Refresh() {
        if !IsObject(this.gui)
            return

        this.loading := true
        Settings.Reload()
        this.FillSections()
        this.FillGeneral()
        this.FillGame()
        this.FillActions()
        this.loading := false
    }

    static FillSections() {
        combo := this.ctl['combo']
        combo.Delete()
        this.sections := []

        for path, sec in Settings.data {
            if !InStr(path, "Firestone.exe")
                continue

            this.sections.Push(path)
            nm := sec.Has("name") ? String(sec.Get("name")) : ""
            combo.Add([nm != "" ? (nm " — " path) : path])
        }

        idx := 0
        Loop this.sections.Length
        {
            if this.sections[A_Index] == this.last_section {
                idx := A_Index
                break
            }
        }

        if !idx && this.sections.Length
            idx := 1

        this.last_section := idx ? this.sections[idx] : ""
        combo.Value := idx
    }

    static FillGeneral() {
        for key, m in this.gctl {
            sec := Settings.Section(m.s)
            this.SetCtl(m, sec.Has(key) ? sec.Get(key) : "")
        }
    }

    static FillGame() {
        name := this.last_section

        for key, m in this.fctl {
            val := Firestone.Defaults.Has(key) ? Firestone.Defaults.Get(key) : ""
            if name != "" && Settings.Section(name).Has(key)
                val := Settings.Section(name).Get(key)
            this.SetCtl(m, val)
        }

        av := Firestone.Defaults.Get("alchemy", "111")
        if name != "" && Settings.Section(name).Has("alchemy")
            av := Settings.Section(name).Get("alchemy")
        av := String(av)
        Loop 3
            this.alchemy[A_Index].Value := (StrLen(av) >= A_Index && SubStr(av, A_Index, 1) == "1") ? 1 : 0

        mv := Firestone.Defaults.Get("map_missions_priority", "")
        if name != "" && Settings.Section(name).Has("map_missions_priority")
            mv := Settings.Section(name).Get("map_missions_priority")
        this.FillMapList(String(mv))
    }

    static SetCtl(m, val) {
        c := m.c
        switch m.t {
            case "chk":
                c.Value := this.ToInt(val) ? 1 : 0
            case "ddl":
                idx := 0
                Loop m.v.Length
                {
                    if String(m.v[A_Index]) == String(val) {
                        idx := A_Index
                        break
                    }
                }
                c.Value := idx
            default:
                c.Value := String(val)
        }
    }

    static FillMapList(val) {
        raw := []
        Loop Parse val, ",", " `t`n`r"
        {
            if A_LoopField != "" && !this.HasStr(raw, A_LoopField)
                raw.Push(A_LoopField)
        }

        items := []
        for t in raw {
            if this.HasStr(this.mission_types, t) && !this.HasStr(items, t)
                items.Push(t)
        }
        for t in this.mission_types {
            if !this.HasStr(items, t)
                items.Push(t)
        }

        this.map_items := items
        lb := this.ctl['maplb']
        lb.Delete()
        lb.Add(items)
        lb.Value := 0
    }

    static HasStr(arr, s) {
        for v in arr {
            if v == s
                return true
        }
        return false
    }

    static FillActions() {
        this.ctl['btnRun'].Text := FirestoneController.running ? "Выключить скрипт" : "Включить скрипт"
        this.ctl['cbPrestige'].Value := FirestoneController.prestige_mode ? 1 : 0
        this.ctl['cbEvents'].Value := this.ToInt(Settings.Section("GLOBAL").Get("EVENT_MODE", 0)) ? 1 : 0
        this.ctl['btnLogs'].Text := DebugLog.enabled ? "Выключить логи" : "Включить логи"
        this.ctl['status'].Text := FirestoneController.running ? "Работает" : "Остановлен"
    }

    static OnSectionChange(*) {
        if this.loading
            return

        i := this.ctl['combo'].Value
        if i >= 1 && i <= this.sections.Length {
            this.last_section := this.sections[i]
            this.loading := true
            this.FillGame()
            this.loading := false
        }
    }

    static OnChange(section, key, type, c, meta, *) {
        if this.loading
            return

        sname := section == "GAME" ? this.last_section : section
        if sname == ""
            return

        sec := Settings.Section(sname)

        switch type {
            case "chk":
                if key == "debug" {
                    this.SetDebug(c.Value ? 1 : 0)
                    return
                }
                if key == "EVENT_MODE" {
                    this.SetEventMode(c.Value ? 1 : 0)
                    return
                }
                sec.Set(key, c.Value ? 1 : 0)
            case "text":
                sec.Set(key, c.Value)
            case "num":
                try n := Integer(Trim(c.Value))
                catch {
                    Tp("«" key "»: нужно целое число")
                    this.loading := true
                    c.Value := String(sec.Get(key, "0"))
                    this.loading := false
                    return
                }
                if n < 0
                    n := 0
                sec.Set(key, n)
            case "ddl":
                if meta.v.Length && c.Value >= 1 && c.Value <= meta.v.Length
                    sec.Set(key, meta.v[c.Value])
        }
    }

    static SetDebug(v) {
        if v {
            DebugLog.Enable()
            Settings.Section("GENERAL").Set("debug", 1)
            try FirestoneController.Menu.Rename("Включить логи", "Выключить логи")
        } else {
            DebugLog.Disable()
            Settings.Section("GENERAL").Set("debug", 0)
            try FirestoneController.Menu.Rename("Выключить логи", "Включить логи")
        }
        this.FillActions()
    }

    static SetEventMode(v) {
        if v {
            Settings.Section("GLOBAL").Set("EVENT_MODE", 1)
            try FirestoneController.Menu.Check("Режим событий")
        } else {
            Settings.Section("GLOBAL").Set("EVENT_MODE", 0)
            try FirestoneController.Menu.Uncheck("Режим событий")
        }
        this.FillActions()
    }

    static OnAlchemy(c, *) {
        if this.loading || this.last_section == ""
            return

        s := ""
        Loop 3
            s .= this.alchemy[A_Index].Value ? "1" : "0"

        Settings.Section(this.last_section).Set("alchemy", s)
    }

    static MapMove(dir, *) {
        if this.loading || this.last_section == ""
            return

        lb := this.ctl['maplb']
        i := lb.Value
        if !i {
            Tp("Выберите тип миссий в списке")
            return
        }

        j := i + dir
        if j < 1 || j > this.map_items.Length
            return

        tmp := this.map_items[i]
        this.map_items[i] := this.map_items[j]
        this.map_items[j] := tmp

        this.loading := true
        lb.Delete()
        lb.Add(this.map_items)
        lb.Value := j
        this.loading := false

        this.SaveMapPriority()
    }

    static SaveMapPriority() {
        out := ""
        first := true
        for s in this.map_items {
            if !first
                out .= ", "
            out .= s
            first := false
        }

        Settings.Section(this.last_section).Set("map_missions_priority", out)
    }

    static DoAction(name, *) {
        if this.loading
            return

        switch name {
            case "run":
                RunOnOff()
            case "prestige":
                PrestigeModeOnOff()
            case "events_mode":
                EventModeOnOff()
            case "logs":
                LogsOnOff()
            case "daily_done":
                SetAllDailyComplete()
            case "daily_reset":
                SetAllDailyUncomplete()
            case "reload":
                Reload()
            default:
                this.RunGameAction(name)
                return
        }

        this.Refresh()
    }

    static RunGameAction(name) {
        f := this.TargetFirestone()
        if !f {
            Tp("Игра не найдена")
            return
        }

        switch name {
            case "act_events":
                FirestoneController.RunEvents(f)
            case "act_mailbox":
                FirestoneController.RunMailbox(f)
            case "act_guard":
                FirestoneController.RunGuard(f)
            case "act_heroes":
                FirestoneController.RunHerosUpgrades(f)
            case "act_bags":
                FirestoneController.RunBags(f)
            case "act_colors":
                FirestoneController.RunBagsColors(f)
        }
    }

    static TargetFirestone() {
        FirestoneController.FindAllWindows()

        MouseGetPos(,, &win)
        try path := WinGetProcessPath(win)
        if IsSet(path) && FirestoneController.Firestones.Has(path)
            return FirestoneController.Firestones[path]

        for p, f in FirestoneController.Firestones {
            if f.Window.Exist()
                return f
        }

        return false
    }

    static ToInt(v, d := 0) {
        if v == ""
            return d

        try
            return v ? 1 : 0
        catch
            return d
    }
}
