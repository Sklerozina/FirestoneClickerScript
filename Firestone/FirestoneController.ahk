Class FirestoneController {
    static Firestones := Map()
    static Menu := FirestoneMenu()
    static prestige_mode := false
    static running := false

    static __New() {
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
}