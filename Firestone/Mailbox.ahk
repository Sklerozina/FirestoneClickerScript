Class Mailbox {
    Firestone := unset
    mails := [
        [534, 137], ; 555, 188
        [534, 280],
        [534, 424],
        [534, 569],
        [534, 714],
    ]

    __New(Firestone) {
        this.Firestone := Firestone
    }

    Do(force := false) {
        DebugLog.Log('== Почта ==')
        
        if !force
        {
            if this.Firestone.Settings.Get('auto_mailbox', 0) == 0
                return

            ; Проверяем значок у иконки почты
            if !this.Firestone.Icons.Red.Check(97, 718, 128, 748) {
                DebugLog.Log('Красная иконка не обнаружена, новой почты нет.')
                return
            }
        }
        
        if !Tools.PixelSearch(22, 736, 79, 782, 0xFED279, 1) { ; На всякий случай проверим, что в облати есть иконка почты
            DebugLog.Log('Не могу найти кнопку почты.')
            return
        }
        
        this.Firestone.Click(58, 764) ; Клик на иконку почты

        this.Firestone.Click(514, 959) ; Клик в самое нижнее письмо, чтобы новые можно было найти по цвету
        
        this.Firestone.ScrollUp(30) ; Прокрутка вверх, на всякий случай
        Tools.Sleep(1000) ; Дать интерфейсу успокоиться

        DebugLog.Log('Проверяю почту...')
        for mail in this.mails
        {
            this.CheckMail(mail[1], mail[2])
        }

        this.Firestone.Esc()
    }

    CheckMail(x, y) {
        DebugLog.Log('Проверяю письмо в (' x 'x' y ')')
        if Tools.PixelSearch(x, y, x+21, y+51, 0xFFC953, 1)
        {
            DebugLog.Log('Нашёл письмо (' x 'x' y ')')
            this.Firestone.Click(x, y)
        }
        else
            return false

        if this.Firestone.Buttons.Green.CheckAndClick(1289, 862, 1315, 914)
        {
            DebugLog.Log('Забрал награду')
            ; Здесь надо сделать проверу на появление второй кнопки для подтверждения получения награды...
            this.Firestone.Buttons.Green.WaitAndClick(1058, 640, 1096, 706, 5000)
            return true
        }
            
    }
}