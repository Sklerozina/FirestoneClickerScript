#Requires AutoHotkey v2.0
#MaxThreadsPerHotkey 2
#SingleInstance Force

AppVersion := "v0.1.40 - Игра 9.1.5"
A_IconTip := "Firestone Clicker " AppVersion

If !IsSet(Firestone_WorkingDir)
	Firestone_WorkingDir := A_WorkingDir

#Include Settings.ahk
#Include Tools.ahk
#Include Logs.ahk

Settings := Ini(Firestone_WorkingDir '\settings.ini')

#Include Firestone
#Include Firestone.ahk
#Include FirestoneController.ahk
#Include SettingsGui.ahk
#Include FirestoneWindow.ahk
#Include Button.ahk
#Include Arena.ahk
#Include Guild.ahk
#Include Oracle.ahk
#Include HeroesUpgrades.ahk
#Include Magazine.ahk
#Include Tavern.ahk
#Include Alchemy.ahk
#Include Guard.ahk
#Include Mechanic.ahk
#Include Library.ahk
#Include Merchant.ahk
#Include Quests.ahk
#Include Bags.ahk
#Include Chests.ahk
#Include Mailbox.ahk
#Include WarCampaignMap.ahk
#Include MapMissions.ahk
#Include MapMission.ahk
#Include MapMissionDomination.ahk
#Include FirestoneMenu.ahk
#Include Events.ahk

InstallKeybdHook
InstallMouseHook

SendMode "Input"
; Thread "Interrupt", 0  ; Make all threads always-interruptible.

; SetDefaultMouseSpeed 25

if Settings.Section('GENERAL').Get('debug', 'none') == 'none'
	Settings.Section('GENERAL').Set('debug', 0)

if Settings.Section('GENERAL').Get('BOT_TOKEN', 'none') == 'none'
	Settings.Section('GENERAL').Set('BOT_TOKEN', '')

if Settings.Section('GENERAL').Get('PROXY_IP', 'none') == 'none'
	Settings.Section('GENERAL').Set('PROXY_IP', '')

if Settings.Section('GENERAL').Get('PROXY_PORT', 'none') == 'none'
	Settings.Section('GENERAL').Set('PROXY_PORT', '')

if Settings.Section('GENERAL').Get('TELEGRAM_CHAT_ID', 'none') == 'none'
	Settings.Section('GENERAL').Set('TELEGRAM_CHAT_ID', '')

if Settings.Section('GLOBAL').Get('EVENT_MODE', 'none') == 'none'
	Settings.Section('GLOBAL').Set('EVENT_MODE', 0)

if Settings.Section('GENERAL').Get('show_gui_on_start', 'none') == 'none'
	Settings.Section('GENERAL').Set('show_gui_on_start', 1)

DebugLog := Logs(Firestone_WorkingDir '\Logs\')
If Settings.Section('GENERAL').Get('debug', 0) {
	FirestoneController.Menu.Rename("Включить логи", 'Выключить логи')
	DebugLog.Enable()
}

A_TrayMenu.Add()
A_TrayMenu.Add("Настройки", (*) => FirestoneController.Gui.Show())

#HotIf WinActive("ahk_exe Firestone.exe")
^+c::{
	MouseGetPos(&x, &y)
	A_Clipboard := x ", " y
	Tp("Координаты курсора скопированы в буфер обмена")
}

^+x::{
	MouseGetPos(&x, &y)
	MouseMove 0, 0
	Sleep 300
	A_Clipboard := x ", " y ", " PixelGetColor(x, y)
	MouseMove x, y
	Tp(A_Clipboard)
}

^+p::{
	text := InputBox('Например:`n1774, 884, 1775, 873','Вставьте координаты (через запятую)').Value
	coords := StrSplit(text, ',', ' ')
	if Mod(coords.Length, 2) != 0 {
		MsgBox("Неверное количество параметров, должно быть кратно двум! " coords.Length)
		return
	}
		

	xy := []
	i := 0
	output := ""

	loop coords.Length / 2
	{
		xy.Push([coords[i+1], coords[i+2]])
		i += 2
	}

	for coords in xy
	{
		if A_Index != 1
			output .= '`n'
		output .= coords[1] 'x' coords[2] ' = ' PixelGetColor(coords[1], coords[2])
	}

	MsgBox(output)
}

^+Space::{
	static toggle := false

	if !toggle
		toggle := true
	else
		toggle := false

	if toggle {
		Tp("Кликер в фоне активирован.")
		SetTimer(DoBackgroundClicker, 50, -100)
	} else {
		Tp("Кликер в фоне выключен.")
		SetTimer(DoBackgroundClicker, 0)
	}
}

; Сменить режим апгрейда героев
^NumpadEnd::FirestoneController.PrestigeModeOnOff
^Numpad1::FirestoneController.PrestigeModeOnOff
#HotIf

#HotIf MouseOverWindow()
RButton::FirestoneController.Menu.Show()
#HotIf

MouseOverWindow() {
	MouseGetPos(&x, &y, &WinId)

	if WinGetTitle(WinId) == 'Firestone'
		return true
	else
		return false
}

^+e:: {
	MsgBox "Скрипт перезапущен."
	Reload
}

^y::FirestoneController.RunOnOff

DoBackgroundClicker() {
	MouseGetPos(&x, &y)
	for Path, Firestone in FirestoneController.Firestones {
		if x > 230 && x < 1512 && y > 268 && y < 779
			ControlClick('X0 Y0',Firestone.Window.hwid)
	}
}

FirestoneController.FindAllWindows()

Tp(text, timeout := -2000) {
	ToolTip text
	SetTimer () => ToolTip(), timeout
}

if Settings.Section('GENERAL').Get('show_gui_on_start', 1)
	FirestoneController.Gui.Show()
