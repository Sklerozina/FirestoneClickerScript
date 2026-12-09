Class FirestoneController {
    static Firestones := Map()
    static Menu := FirestoneMenu()
    static Gui := SettingsGui()
    static prestige_mode := false
    static running := false
    static saved_mouse_position_x := 0
    static saved_mouse_position_y := 0
    static last_run := 0
    static DoWorkTimer := ""
    static StartTimer := ""
    static PrestigeTimer := ""

    static __New() {
        this.DoWorkTimer := ObjBindMethod(this, "DoWork")
        this.StartTimer := ObjBindMethod(this, "DoWork", true)
        this.PrestigeTimer := ObjBindMethod(this, "DoPrestigeUpgrades")
        this.FindAllWindows()
    }

    static RestartAllWindows() {
        for Path, Firestone in this.Firestones
        {
            Firestone.Restart()
        }
    }

    static FindAllWindows(){
        hwids := WinGetList("ahk_exe Firestone.exe")

        for hwid in hwids {
            If InStr(WinGetTitle(hwid), 'Firestone') {
                path := WinGetProcessPath(hwid)
                if this.Firestones.Has(path)
                {
                    this.Firestones.Get(path).Window.SetHwid(hwid)
                }
                else
                {
                    this.Firestones.Set(path, Firestone(hwid))
                }
            }
        }
    }

    static GetFirestone(window) {
        path := WinGetProcessPath(window)

        if !this.Firestones.Has(path) {
            MsgBox 'Перезапустите скрипт и попробуйте ещё раз!'
            return false
        }

        return this.Firestones.Get(path)
    }

    static GetFirestoneCursor() {
        MouseGetPos(,, &window)
        return this.GetFirestone(window)
    }

    static ResolveTarget(args*) {
        for a in args
        {
            if a is Firestone
                return a
        }

        return this.GetFirestoneCursor()
    }

    static RunSingle(Firestone, Method) {
        if !Firestone
            return

        try
        {
            Firestone.BackToMainScreen()
            Method()
        }
        catch String as err
        {
            DebugLog.Log("Прерываю работу. " . err . " (From Catch)")
            Tp "Прерываю работу. " . err, -2000
        }
    }

    static RunMailbox(args*) {
        Firestone := this.ResolveTarget(args*)
        if !Firestone
            return
        this.RunSingle(Firestone, ObjBindMethod(Firestone.Mailbox, 'Do', true))
    }

    static RunGuard(args*) {
        Firestone := this.ResolveTarget(args*)
        if !Firestone
            return
        try
        {
            Firestone.BackToMainScreen()
            Firestone.City()
            Firestone.Guard.Do(true)
            Firestone.Esc()
        }
        catch String as err
        {
            DebugLog.Log("Прерываю работу. " . err . " (From Catch)")
            Tp "Прерываю работу. " . err, -2000
        }
    }

    static RunHerosUpgrades(args*) {
        Firestone := this.ResolveTarget(args*)
        if !Firestone
            return
        this.RunSingle(Firestone, ObjBindMethod(Firestone.HerosUpgrades, 'Do'))
    }

    static RunBags(args*) {
        Firestone := this.ResolveTarget(args*)
        if !Firestone
            return
        this.RunSingle(Firestone, ObjBindMethod(Firestone.Bags, 'Do'))
    }

    static RunBagsColors(args*) {
        Firestone := this.ResolveTarget(args*)
        if !Firestone
            return
        this.RunSingle(Firestone, ObjBindMethod(Firestone.Bags.Chests, 'WriteColors'))
    }

    static RunEvents(args*) {
        Firestone := this.ResolveTarget(args*)
        if !Firestone
            return
        this.RunSingle(Firestone, ObjBindMethod(Firestone.Events, 'Do'))
    }

    static LogsOnOff() {
        if DebugLog.enabled {
            Tp 'Логирование выключено'
            this.Menu.Rename('Выключить логи', "Включить логи")
            DebugLog.Disable()
            Settings.Section('GENERAL').Set('debug', 0)
        } else {
            Tp 'Логирование включено'
            this.Menu.Rename("Включить логи", 'Выключить логи')
            DebugLog.Enable()
            Settings.Section('GENERAL').Set('debug', 1)
        }

        this.Gui.Sync()
    }

    static RunOnOff() {
        static toggled := false

        toggled := !toggled
        this.running := toggled

        if !toggled {
            Tp "Скрипт приостановлен."
            this.Menu.Uncheck('Выключить')
            this.Menu.Rename('Выключить', 'Включить')
            SetTimer(this.StartTimer, 0)
            SetTimer(this.DoWorkTimer, 0)
        }

        if toggled
        {
            Tp "Запускаю.", -1000
            this.Menu.Check('Включить')
            this.Menu.Rename('Включить', 'Выключить')
            MouseGetPos(&mx, &my)
            this.saved_mouse_position_x := mx
            this.saved_mouse_position_y := my

            SetTimer(this.DoWorkTimer, 300000)
            SetTimer(this.StartTimer, -1000)
        }

        this.Gui.Sync()
    }

    static PrestigeModeOnOff() {
        this.prestige_mode := !this.prestige_mode

        for Path, Firestone in this.Firestones
        {
            Firestone.prestige_mode := this.prestige_mode
        }

        if this.prestige_mode {
            Tp "Режим престижа"
            this.Menu.Check('Режим престижа')
            SetTimer this.PrestigeTimer, 60000
        }
        else
        {
            Tp "Обычный режим"
            this.Menu.Uncheck('Режим престижа')
            SetTimer this.PrestigeTimer, 0
        }

        this.Gui.Sync()
    }

    static EventModeOnOff() {
        event_mode := Settings.Section('GLOBAL').Get('EVENT_MODE', 0)

        if !event_mode {
            Tp "Режим событий включён"
            this.Menu.Check('Режим событий')
            Settings.Section('GLOBAL').Set('EVENT_MODE', 1)
        }
        else
        {
            Tp "Режим событий выключен"
            this.Menu.Uncheck('Режим событий')
            Settings.Section('GLOBAL').Set('EVENT_MODE', 0)
        }

        this.Gui.Sync()
    }

    static SetAllDailyComplete() {
        date := FormatTime(, 'yyyyMMdd')

        for key, value in Settings.data {
            if InStr(key, 'Firestone.exe')
            {
                Settings.Section(key).Set('daily_merchant', 1)
                Settings.Section(key).Set('daily_arena', 1)
                Settings.Section(key).Set('daily_tavern', 1)
                Settings.Section(key).Set('daily_crystal', 1)
                Settings.Section(key).Set('daily_magazine', 1)
                Settings.Section(key).Set('daily_scarab_free', 1)
                Settings.Section(key).Set('daily_date', date)
            }
        }
    }

    static SetAllDailyUncomplete() {
        if MsgBox("Вы уверены?", "Сбросить счётчик дейликов", 0x4) == "No"
            return

        if MsgBox("Вы ТОЧНО уверены? Это заставит скрипт попытаться сделать все дейлики ещё раз!", "Сбросить счётчик дейликов", 0x4) == "No"
            return

        for key, value in Settings.data {
            if InStr(key, 'Firestone.exe')
            {
                Settings.Section(key).Set('daily_merchant', 0)
                Settings.Section(key).Set('daily_arena', 0)
                Settings.Section(key).Set('daily_tavern', 0)
                Settings.Section(key).Set('daily_crystal', 0)
                Settings.Section(key).Set('daily_magazine', 0)
                Settings.Section(key).Set('daily_scarab_free', 0)
            }
        }
    }

    static DoWork(force := false) {
        static delay := 300000

        if !this.running
            return

        Thread("NoTimers") ; Чтобы задача не прерывалась другими таймерами
        this.FindAllWindows()

        ; Если мышка двигалась или нажималась клавиатура пока спали, пропускаем задачу
        MouseGetPos(&Mx, &My)

        ; Если мышка двигалась или нажималась клавиатура пока спали, пропускаем задачу
        If((A_TimeIdlePhysical >= delay && this.saved_mouse_position_x == Mx && this.saved_mouse_position_y == My) || force == true) {
            Settings.Reload()
            DebugLog.Log('====`nНачинаю работу!', "`n`n")

            for Path, Firestone in this.Firestones
            {
                DebugLog.Log('Окно ' . Path ' [' Firestone.Window.hwid ']', "`n")
                DebugLog.Log('Перезапуск был ' FormatTime(Firestone.Window.last_start, "dd.MM.yy HH:mm") ' ' DateDiff(A_Now, Firestone.Window.last_start, 'Hours') ' ч. назад.')

                try
                {
                    if Firestone.Settings.Get('auto_restart_every_hours', 0) > 0 &&
                        Firestone.Settings.Get('run_string', '') != '' &&
                        DateDiff(A_Now, Firestone.Window.last_start, 'Hours') >= Firestone.Settings.Get('auto_restart_every_hours', 0) && Firestone.Window.Exist()
                    {
                        DebugLog.Log('Пришло время автоматического перезапуска игры')
                        Firestone.Restart()
                    }

                    if !Firestone.Window.Exist() && Firestone.Settings.Get('autorun_if_notfound', 0) {
                        DebugLog.Log('Окно с игрой не найдено, запуск.')
                        result_yn := MsgBox("Запуск игры через 30 секунд...",, "Y/N/C T30")
                        if (result_yn = "Timeout" || result_yn = "Yes") {
                            Firestone.Restart()
                        } else if result_yn = "Cancel" {
                            this.RunOnOff()
                        } else if result_yn = "No" {
                            DebugLog.Log('Запуск отложен!')
                            throw 'Запуск отложен!'
                        }
                    } else if !Firestone.Window.Exist() {
                        continue
                    }

                    if Firestone.force_restart == true && Firestone.Settings.Get('run_string', '') != '' {
                        DebugLog.Log('Принудительный перезапуск игры.')
                        Firestone.Restart()
                        Firestone.force_restart := false
                    }

                    ; Sleep 1000 ; Заглушка, чтобы пошёл таймер в A_TimeIdlePhysical
                    Firestone.BackToMainScreen()
                    Tools.Sleep 1000

                    ; Сбрасываем дейлики
                    if Firestone.Icons.Red.Check(1883, 508, 1911, 541)
                        Firestone.ResetDailysTimer()

                    Firestone.Mailbox.Do()
                    Firestone.HerosUpgrades.Do()
                    Firestone.City() ; зайти в город
                    Firestone.Magazine.Do()
                    Firestone.Merchant.Do()
                    Firestone.Tavern.Do()
                    Firestone.Alchemy.Do()
                    Firestone.Guard.Do()
                    Firestone.Mechanic.Do() ; Механик
                    Firestone.Guild.Do() ; Экспедиции

                    if Firestone.Settings.Get('auto_research') == 1
                        Firestone.Library.Do()

                    Firestone.Oracle.Do()
                    Firestone.Esc()
                    Firestone.BackToMainScreen() ;; Страховка перед заходом на карту

                    Firestone.WarCampaignMap.Do()

                    if Firestone.Settings.Get('open_boxes') == 1
                        Firestone.Bags.Do()

                    if Firestone.Settings.Get('auto_complete_quests') == 1
                        Firestone.Quests.Do()

                    if Firestone.Settings.Get('auto_arena', 0) == 1 && Firestone.Settings.Get('daily_arena', false) == false {
                        Firestone.Arena.Do()
                    }

                    if Firestone.Settings.Get('auto_events', 0) == 1 {
                        Firestone.Events.Do()
                    }

                    if Firestone.Settings.Get('send_game_to_background', 0) == 1 {
                        Firestone.Window.Deactivate()
                    }

                    DebugLog.Log('==== Закончил работу!', "`n")
                }
                catch String as err
                {
                    DebugLog.Log("Прерываю работу. " . err . " (From Catch)")
                    Tp "Прерываю работу. " . err, -2000
                    delay := 180000
                    ; SetTimer this.DoWorkTimer, delay ; Если мышь двигалась, то следующий раз будет через 3 минуты
                    break
                }
            }

            this.last_run := A_Now
            delay := 300000
            if this.running
                SetTimer this.DoWorkTimer, delay ; Если мышь не двигалась, то продолжаем через 5 минут
        }
        else
        {
            DebugLog.Log('Мышь двигалась или были нажатия клавиатуры. Работа отложена.', "`n")
            delay := 120000
            if this.running
                SetTimer this.DoWorkTimer, delay ; Если мышь двигалась, то следующий раз будет через 2 минуты
        }

        MouseGetPos(&mx, &my)
        this.saved_mouse_position_x := mx
        this.saved_mouse_position_y := my
    }

    static DoPrestigeUpgrades(force := false) {
        ; Проверяем, когда последний раз запускалась основная работа и откладываем запуск, если уже пора
        if this.last_run != 0 && DateDiff(A_Now, this.last_run, 'Seconds') > 300
            return

        MouseGetPos(&Mx, &My)
        this.FindAllWindows()

        ; Если мышка двигалась или нажималась клавиатура пока спали, пропускаем задачу
        If((A_TimeIdle >= 60000 && this.saved_mouse_position_x == Mx && this.saved_mouse_position_y == My) || force == true) {
            DebugLog.Log('====`nНачинаю работу! Режим престижа!', "`n`n")

            for Path, Firestone in this.Firestones
            {
                if !Firestone.Window.Exist()
                    continue

                DebugLog.Log('Окно ' . WinGetProcessPath(Firestone.Window.hwid), "`n")

                try
                {
                    Sleep 1000 ; Заглушка, чтобы пошёл таймер в A_TimeIdlePhysical
                    Firestone.BackToMainScreen()
                    Tools.Sleep 1000
                    Firestone.HerosUpgrades.Do()
                }
                catch String as err
                {
                    DebugLog.Log("Прерываю работу. " . err . " (From Catch)")
                    Tp "Прерываю работу. " . err, -2000
                    break
                }
            }
        }
        else {
            DebugLog.Log('Режим престижа. Мышь двигалась или были нажатия клавиатуры. Работа отложена.', "`n")
        }

        MouseGetPos(&mx, &my)
        this.saved_mouse_position_x := mx
        this.saved_mouse_position_y := my
    }
}