Class FirestoneMenu extends Menu {
    __New() {
        this.FirestoneRunMenu := Menu()

        this.Add(AppVersion, (*) => (0))
        this.Disable(AppVersion)
        this.Add()
        this.Add("Включить", (*) => (
            FirestoneController.RunOnOff()
        )) ; вкл/выкл
        this.Add("Режим престижа", (*) => (
            FirestoneController.PrestigeModeOnOff()
        ))
        this.Add("Режим событий", (*) => (
            FirestoneController.EventModeOnOff()
        ))
        this.Add("Настройки…", (*) => (
            FirestoneController.Gui.Show()
        ))

        this.Add()
        this.Add('Действия', this.FirestoneRunMenu)
        
        this.Add()
        this.Add("Пометить все дейлики сделанными", (*) => (
            FirestoneController.SetAllDailyComplete()
        ))
        this.Add("Сбросить дейлики (Сделать все ещё раз)", (*) => (
            FirestoneController.SetAllDailyUncomplete()
        ))
        this.Add()
        this.Add("Включить логи", (*) => (
            FirestoneController.LogsOnOff()
        ))
        this.Add("Перезапустить скрипт", (*) => (
            Reload()
        ))
        this.Add()
        this.Add("Закрыть меню", (*) => (0))

        this.CreateSubMenu()

        if Settings.Section('GLOBAL').Get('EVENT_MODE', 0)
            this.Check('Режим событий')
    }

    CreateSubMenu() {
        this.FirestoneRunMenu.Add('Проверить события', ObjBindMethod(FirestoneController, 'RunEvents'))
        this.FirestoneRunMenu.Add('Проверить почту', ObjBindMethod(FirestoneController, 'RunMailbox'))
        this.FirestoneRunMenu.Add('Прокачка стража', ObjBindMethod(FirestoneController, 'RunGuard'))
        this.FirestoneRunMenu.Add('Прокачать героев', ObjBindMethod(FirestoneController, 'RunHerosUpgrades'))
        this.FirestoneRunMenu.Add('Открыть сундуки', ObjBindMethod(FirestoneController, 'RunBags'))
        this.FirestoneRunMenu.Add('Сканировать цвета в сумках', ObjBindMethod(FirestoneController, 'RunBagsColors'))
        
    }
}
