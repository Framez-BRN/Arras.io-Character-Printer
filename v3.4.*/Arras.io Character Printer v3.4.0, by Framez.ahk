
; genuinely hope the code is as readable as possible for anyone wanting to learn ahk, lol would honestly be amazing to know someone learned from my script, like i did from others. (almost all code parts are grouped into categories now, for very easy searching and organization.)
; tip for anyone reading this: use apps like Visual Studio Code for an even cleaner look of the code. (use the arrows on the left sidebar, besides the line numbers.)

;\\\\\ Auto-Execution / Startup /////

    ;\\\\ Directives ////

        #Requires AutoHotkey v1.1

        #InstallKeybdHook
        #InstallMouseHook

        #SingleInstance Force
        #Persistent
        #NoEnv

    ;//// Directives \\\\


    ;\\\\ Global Settings ////

        SetKeyDelay -1
        SetMouseDelay 0
        SetBatchLines, -1

    ;//// Global Settings \\\\


    ;\\\\ Booleans ////
    
        keyInput := false

        quickOptions := true
        quickOptionsConfirmPending := false
        quickOptionsCollapsed := false
        quickOptionsGuiInitialized := false

        sendEnterAfterCancel := false

        isPrintingCancelled := false
        isPrinting := false

        doubleTapToPrint := false
        doubleTapPendingKey := ""

        deleteAfterPrint := false

        blockPhysicalInput := true

        sandboxPausedScript := false

        sandboxTimer := false

        showUnpausedTooltip := true
        showPausedTooltip := true

        sandboxWasHeld := false

        drawMode := false

        pauseAfterPrint := true

        pauseOnUserInput := true
        userInputDetected := false
        userInputMonitoring := false

    ;//// Booleans \\\\


    ;\\\\ Strings ////

        selectedProfile := "Profile 1"
        profileName1 := "Profile 1"
        profileName2 := "Profile 2"
        profileName3 := "Profile 3"
        profileNameInput := ""
    
        selectedFont := "Default Font"

        startPaused := "Paused"

        sandboxBind := "``"

        selectedPauseBind := ""
        pauseBind := "RCtrl"

        selectedDrawBind := ""
        drawBind := "F4"

        selectedPositionBind := ""
        positionBind := "F3"

        keys := "0|1|2|3|4|5|6|7|8|9|A|Alt|AppsKey|B|Backspace|Browser_Back|Browser_Favorites|Browser_Forward|Browser_Home|Browser_Refresh|Browser_Search|Browser_Stop|C|CapsLock|Ctrl|D|Delete|Down|E|End|Enter|Escape|F|F1|F2|F3|F4|F5|F6|F7|F8|F9|F10|F11|F12|F13|F14|F15|F16|F17|F18|F19|F20|F21|F22|F23|F24|G|H|Home|I|Insert|J|K|L|Launch_App1|Launch_App2|Launch_Mail|Launch_Media|LAlt|LCtrl|Left|Lshift|LWin|M|Media_Next|Media_Play_Pause|Media_Prev|Media_Stop|N|NumLock|Numpad0|Numpad1|Numpad2|Numpad3|Numpad4|Numpad5|Numpad6|Numpad7|Numpad8|Numpad9|NumpadAdd|NumpadDiv|NumpadDot|NumpadEnter|NumpadMult|NumpadSub|O|P|Pause|PgDn|PgUp|PrintScreen|Q|R|RAlt|RCtrl|Right|Rshift|RWin|S|ScrollLock|Space|T|Tab|U|Up|V|Volume_Down|Volume_Mute|Volume_Up|W|X|XButton1|XButton2|Y|Z|``|'|,|-|.|/|;|=|[|\|]"


        settingsFile := A_ScriptDir "\settings(ACP).ini"

        SpecialChars := Chr(8226) . " Special characters:  ?  !  .  ,  =  ~  +  " Chr(34) "  '  #  -  /  ()  {}  []  " Chr(37) "  " Chr(59) "  :  <  >  _  \  $  §  |  ^  °  &  €  @"

    ;//// Strings \\\\


    ;\\\\ Integers ////

        prevX := 0
        prevY := 0

        statusGuiX := 60
        statusGuiY := 800

        printStartX := 707
        printStartY := 484

        quickOptionsGuiX := 1600
        quickOptionsGuiY := 510

        orbCount := 2

        printSpeed := 50

        printDelay := 200

        drawModeSpeed := 100

    ;//// Integers \\\\


    ;\\\\ Extras ////

        LoadSettings()

        CreatePrinterStatusGUI()

        CreateMainMenuGUI()

        SetTimer, CheckArrasFocus, 100

        if (sandboxTimer)
            SetTimer, CheckSandboxKey, 50

        keyInput := (startPaused = "Unpaused")

    ;//// Extras \\\\

;///// Auto-Execution / Startup \\\\\



;\\\\\ Control Keys /////

    $<^<!s::
        Suspend, Permit
        Suspend
    return

    $<^<!e::
        Suspend, Permit
        ExitApp
    return

    $<^<!r::
        Suspend, Permit
        Reload
    return

;///// Control Keys \\\\\



;\\\\\ Guis /////

    ;\\\\ Main Menu GUI ////

        CreateMainMenuGUI()
        {
            Gui, 1:Destroy

            Gui, 1:Font, s18 Bold
            Gui, 1:Add, Text, x50 y20 w400 Center, ATTENTION
            Gui, 1:Font, s14 Bold, Calibri
            Gui, 1:Add, Text, x15 y+3 w470 Center, I am not responsible for the things you do with my script.
            Gui, 1:Add, Text, x15 y+0 w470 Center, I do not condone abuse or any other forms of miss-use using my script.

            Gui, 1:Font, s14 Norm, Calibri
            Gui, 1:Add, Text, x50 y+30 w400 Center, If this is your first time using the script, please go to the options and assign your own sandbox key that you use, otherwise the script will not function.
            Gui, 1:Font, s13 Norm, Calibri

            Gui, 1:Add, Button, x50 y260 w100 h28 gShowUpdates, Changelog
            Gui, 1:Add, Button, x200 y260 w100 h28 gShowHelp, Help 
            Gui, 1:Add, Button, x350 y260 w100 h28 gShowOptions, Options

            Gui, 1:Show, w500 h300, Arras.io Character Printer

            WinActivate, ahk_id Arras.io Character Printer
        }
        return

        GuiClose:
            if GetKeyState("Shift", "P")
            {
                ExitApp
            }
            else
            {
                MsgBox, 4, Confirm Close, Are you sure you want to exit the script?
                IfMsgBox, Yes
                    ExitApp
            }
        return

    ;//// Main Menu GUI \\\\


    ;\\\\ Help GUI ////

        ShowHelp:
            Gui, 2:Destroy

            Gui, 2:Font, s14 Bold, Calibri
            Gui, 2:Add, Text, x15 y10 w350, List of printable characters:
            Gui, 2:Font, s12 Norm,

            Gui, 2:Add, Text, x25 y+5 w200, • Full Alphabet: A-Z
            Gui, 2:Add, Text, x25 y+1 w200, • All numbers: 0-9
            Gui, 2:Add, Text, x25 y+1, % SpecialChars


            Gui, 2:Font, s14 Bold,
            Gui, 2:Add, Text, x15 y+25 w350, Info/Help:
            Gui, 2:Font, s12 Norm,

            Gui, 2:Add, Text, x25 y+8 w770, • How to print: to print a character simply press it on your keyboard while the script is unpaused.
            Gui, 2:Add, Text, x36 y+0 w770, (see list of currently supported characters above.)
            Gui, 2:Add, Text, x25 y+8 w770, • Recommended setup to print: be lvl 45, with default fov and default tank size.
            Gui, 2:Add, Text, x36 y+0 w770, (other tank sizes/fovs will yield differently sized characters than the default size.)
            Gui, 2:Add, Text, x25 y+8 w770, • To see if the script is paused or not, look for a text box at the bottom left of your screen.
            Gui, 2:Add, Text, x36 y+0 w770, (optionally, you can drag-click the box to anywhere on screen, and the script will remember the position you chose.)
            Gui, 2:Add, Text, x25 y+8 w770, • The last orb in the chain is the orb you need to drag in order to move the entire character.
            Gui, 2:Add, Text, x36 y+0 w770, (its recommended to use ``W-hirlpool instead of ``D-rag, that way its easier to seperate jointed from non jointed orbs.)
            Gui, 2:Add, Text, x25 y+8 w770, • Joint together the last orb of each character to make words and phrases.


            Gui, 2:Font, s14 Bold,
            Gui, 2:Add, Text, x15 y+25 w350, Default Keys:
            Gui, 2:Font, s12 Norm,

            Gui, 2:Add, Text, x25 y+0 w770, • F1 = bring up main menu
            Gui, 2:Add, Text, x25 y+0 w770, • F2 = bring up options screen
            Gui, 2:Add, Text, x25 y+0 w770, • RShift = pause/unpause script
            Gui, 2:Add, Text, x25 y+0 w770, • Enter = auto pauses the script whenever typing
            Gui, 2:Add, Text, x25 y+0 w770, • CTRL + ALT + S = suspend script
            Gui, 2:Add, Text, x25 y+0 w770, • CTRL + ALT + E = exit script
            Gui, 2:Add, Text, x25 y+0 w770, • CTRL + ALT + R = reload script

            Gui, 2:Show, w810 h560, Help Menu
        Return


        CloseHelp:
            Gui, 2:Destroy
        Return

    ;//// Help GUI \\\\


    ;\\\\ Options GUI ////

        ;\\\ GUI ///

            ShowOptions:
                Gui, 3:Destroy

                Gui, 3:Color, F2F2F2
                Gui, 3:Font, s12 Norm, Calibri

                Gui, 3:Add, DropDownList, vprofileChoice gProfileSelect x15 y12 w150, %profileName1%|%profileName2%|%profileName3%
                GuiControl, 3:Choose, profileChoice, 1

                Gui, 3:Add, Edit, vprofileNameInput gProfileNameChanged x+7 y12 w180 Limit20
                GuiControl, 3:, profileNameInput, % GetCurrentProfileName()

                Gui, 3:Font, s12 Norm, Calibri
                Gui, 3:Add, Text, vStartupStateTitle x540 y16.5 w200, Startup State
                Gui, 3:Add, Button, vstartPaused gStartupState x630 y12 w100 h30, %startPaused%

                Gui, 3:Font, s11 Bold, Calibri
                Gui, 3:Add, Text, x15 y65 w135 h25, CATEGORIES

                Gui, 3:Font, s11 Norm, Calibri
                Gui, 3:Add, Button, x15 y95 w135 h38 gOptionsTabToggles, Toggles
                Gui, 3:Add, Button, x15 y138 w135 h38 gOptionsTabSliders, Sliders
                Gui, 3:Add, Button, x15 y181 w135 h38 gOptionsTabKeys, Keys
                Gui, 3:Add, Button, x15 y224 w135 h38 gOptionsTabOther, Other

                Gui, 3:Add, Text, x170 y65 w570 h1 0x10

                Gui, 3:Font, s16 Bold, Calibri
                Gui, 3:Add, Text, vOptionsPageTitle x185 y85 w530 h30, Toggles

                Gui, 3:Font, s11 Norm, Calibri
                Gui, 3:Add, Text, vOptionsPageDescription x185 y120 w530 h20, Settings for enabling and disabling script features.

                Gui, 3:Add, Text, x185 y160 w530 h1 0x10


                Gui, 3:Font, s12 Bold, Calibri
                Gui, 3:Add, CheckBox, vQuickOptions gQuickOptionsToggle Checked%quickOptions% x185 y185, Show Quick Options Gui

                Gui, 3:Font, s11 Norm, Calibri
                Gui, 3:Add, CheckBox, vsandboxTimer gSandboxTimerToggle Checked%sandboxTimer% x185 y+25, Pause Script while holding Sandbox Key
                Gui, 3:Add, CheckBox, vshowPausedTooltip gPauseTooltipToggle Checked%showPausedTooltip% x185 y+15, Show "Script Paused" tooltip
                Gui, 3:Add, CheckBox, vShowUnpausedTooltip gUnpausedTooltipToggle Checked%showUnpausedTooltip% x185 y+15, Show "Script Unpaused" tooltip
                Gui, 3:Add, CheckBox, vPauseAfterPrint gPauseAfterPrintToggle Checked%pauseAfterPrint% x185 y+15, Pause script after each print
                Gui, 3:Add, CheckBox, vPauseOnUserInput gPauseOnUserInputToggle Checked%pauseOnUserInput% x185 y+15, Pause if key pressed while printing
                Gui, 3:Add, CheckBox, vdoubleTapToPrint gDoubleTapToPrintToggle Checked%doubleTapToPrint% x185 y+15, Double-Tap to print
                Gui, 3:Add, CheckBox, vdeleteAfterPrint gdeleteAfterPrintToggle Checked%deleteAfterPrint% x185 y+15, Delete after print
                if (orbCount = 1)
                    GuiControl, 3:Disable, deleteAfterPrint
                Gui, 3:Add, CheckBox, vblockPhysicalInput gBlockPhysicalInputToggle Checked%blockPhysicalInput% x185 y+15, Block Input when printing


                Gui, 3:Font, s11 Norm, Calibri
                Gui, 3:Add, Text, vOrbCountTitle x185 y185 w600, Orb Amount | 1 = 1 orb per "point" (recommended amount: 2)
                Gui, 3:Add, Slider, vorbCount gOrbCountChange x185 y+5 w250 Range1-3 TickInterval1 ToolTip, %orbCount%
                Gui, 3:Add, Text, vOrbCountLabel x+5 yp w100, %orbCount%

                Gui, 3:Add, Text, vPrintSpeedTitle x185 y+35 w600, Printing Speed | lower number = faster (recommended amount: 50ms)
                Gui, 3:Add, Slider, vprintSpeed gPrintSpeedChange x185 y+5 w280 Range50-200 TickInterval50 Line50 Page50 ToolTip, %printSpeed%
                Gui, 3:Add, Text, vPrintSpeedLabel x+5 yp w130, % FormatMsLabel(printSpeed)

                Gui, 3:Add, Text, vPrintDelayTitle x185 y+35 w600, Printing Delay | higher number = longer time until print starts (recommended amount: 200ms)
                Gui, 3:Add, Slider, vprintDelay gPrintDelayChange x185 y+5 w360 Range200-1000 TickInterval200 Line200 Page200 ToolTip, %printDelay%
                Gui, 3:Add, Text, vPrintDelayLabel x+5 yp w130, % FormatMsLabel(printDelay)

                Gui, 3:Add, Text, vDrawModeSpeedTitle x185 y+35 w600, Draw Mode Speed | lower number = faster (recommended amount: 100ms)
                Gui, 3:Add, Slider, vdrawModeSpeed gDrawModeSpeedChange x185 y+5 w360 Range100-300 TickInterval50 Line50 Page50 ToolTip, %drawModeSpeed%
                Gui, 3:Add, Text, vDrawModeSpeedLabel x+5 yp w130, % FormatMsLabel(drawModeSpeed)


                pauseBindDisplay := FormatBindDisplay(pauseBind)
                sandboxBindDisplay := FormatBindDisplay(sandboxBind)
                drawBindDisplay := FormatBindDisplay(drawBind)
                positionBindDisplay := FormatBindDisplay(positionBind)

                Gui, 3:Add, Text, vPauseBindTitle x185 y185 w530, Pause Key
                Gui, 3:Add, Edit, ReadOnly vpauseBindDisplay x185 y+7 w150, %pauseBindDisplay%
                Gui, 3:Add, Button, vRecordPauseBindButton x+10 yp w160 h25 gRecordPauseBind, Record Pause Key

                Gui, 3:Add, Text, vSandboxBindTitle x185 y+25 w530, Sandbox Key
                Gui, 3:Add, Edit, ReadOnly vsandboxBindDisplay x185 y+7 w150, %sandboxBindDisplay%
                Gui, 3:Add, Button, vRecordSandboxBindButton x+10 yp w160 h25 gRecordSandboxBind, Record Sandbox Key

                Gui, 3:Add, Text, vDrawBindTitle x185 y+25 w530, Drawing Mode Key
                Gui, 3:Add, Edit, ReadOnly vdrawBindDisplay x185 y+7 w150, %drawBindDisplay%
                Gui, 3:Add, Button, vRecordDrawBindButton x+10 yp w160 h25 gRecordDrawBind, Record Drawing Key

                Gui, 3:Add, Text, vPositionBindTitle x185 y+25 w530, Print Position Key
                Gui, 3:Add, Edit, ReadOnly vpositionBindDisplay x185 y+7 w150, %positionBindDisplay%
                Gui, 3:Add, Button, vRecordPositionBindButton x+10 yp w160 h25 gRecordPositionBind, Record Position Key


                Gui, 3:Add, Text, vSelectedFontTitle x185 y185 w200, Character Font
                Gui, 3:Add, DropDownList, vselectedFont gFontSelect x185 y+5 w180, Default Font|Legacy Font
                GuiControl, 3:ChooseString, selectedFont, %selectedFont%

                ShowOptionsTab("Toggles")

                Gui, 3:Show, w790 h560, Options
            Return

            CloseOptions:
                Gui, 3:Destroy
            Return

        ;/// GUI \\\


        ;\\\ Tab Logic ///

            OptionsTabToggles:
                ShowOptionsTab("Toggles")
            Return

            OptionsTabSliders:
                ShowOptionsTab("Sliders")
            Return

            OptionsTabKeys:
                ShowOptionsTab("Keys")
            Return

            OptionsTabOther:
                ShowOptionsTab("Other")
            Return


            ShowOptionsTab(tab)
            {
                if (tab = "Toggles")
                    description := "Settings for enabling and disabling script features."
                else if (tab = "Sliders")
                    description := "Adjust printing and drawing speeds and other numeric settings."
                else if (tab = "Keys")
                    description := "Choose the keyboard keys used to control the script."
                else if (tab = "Other")
                    description := "Additional settings, appearance, and startup behavior."

                GuiControl, 3:, OptionsPageTitle, %tab%
                GuiControl, 3:, OptionsPageDescription, %description%

                GuiControl, 3:Hide, QuickOptions
                GuiControl, 3:Hide, sandboxTimer
                GuiControl, 3:Hide, showPausedTooltip
                GuiControl, 3:Hide, ShowUnpausedTooltip
                GuiControl, 3:Hide, PauseAfterPrint
                GuiControl, 3:Hide, PauseOnUserInput
                GuiControl, 3:Hide, doubleTapToPrint
                GuiControl, 3:Hide, deleteAfterPrint
                GuiControl, 3:Hide, blockPhysicalInput


                GuiControl, 3:Hide, OrbCountTitle
                GuiControl, 3:Hide, orbCount
                GuiControl, 3:Hide, OrbCountLabel
                GuiControl, 3:Hide, PrintSpeedTitle
                GuiControl, 3:Hide, printSpeed
                GuiControl, 3:Hide, PrintSpeedLabel
                GuiControl, 3:Hide, PrintDelayTitle
                GuiControl, 3:Hide, printDelay
                GuiControl, 3:Hide, PrintDelayLabel
                GuiControl, 3:Hide, DrawModeSpeedTitle
                GuiControl, 3:Hide, drawModeSpeed
                GuiControl, 3:Hide, DrawModeSpeedLabel


                GuiControl, 3:Hide, PauseBindTitle
                GuiControl, 3:Hide, pauseBindDisplay
                GuiControl, 3:Hide, RecordPauseBindButton

                GuiControl, 3:Hide, SandboxBindTitle
                GuiControl, 3:Hide, sandboxBindDisplay
                GuiControl, 3:Hide, RecordSandboxBindButton

                GuiControl, 3:Hide, DrawBindTitle
                GuiControl, 3:Hide, drawBindDisplay
                GuiControl, 3:Hide, RecordDrawBindButton

                GuiControl, 3:Hide, PositionBindTitle
                GuiControl, 3:Hide, positionBindDisplay
                GuiControl, 3:Hide, RecordPositionBindButton


                GuiControl, 3:Hide, SelectedFontTitle
                GuiControl, 3:Hide, selectedFont


                if (tab = "Toggles")
                {
                    GuiControl, 3:Show, QuickOptions

                    GuiControl, 3:Show, sandboxTimer
                    GuiControl, 3:Show, showPausedTooltip
                    GuiControl, 3:Show, ShowUnpausedTooltip
                    GuiControl, 3:Show, PauseAfterPrint
                    GuiControl, 3:Show, PauseOnUserInput
                    GuiControl, 3:Show, doubleTapToPrint
                    GuiControl, 3:Show, deleteAfterPrint
                    GuiControl, 3:Show, blockPhysicalInput
                }

                else if (tab = "Sliders")
                {
                    GuiControl, 3:Show, OrbCountTitle
                    GuiControl, 3:Show, orbCount
                    GuiControl, 3:Show, OrbCountLabel

                    GuiControl, 3:Show, PrintSpeedTitle
                    GuiControl, 3:Show, printSpeed
                    GuiControl, 3:Show, PrintSpeedLabel

                    GuiControl, 3:Show, PrintDelayTitle
                    GuiControl, 3:Show, printDelay
                    GuiControl, 3:Show, PrintDelayLabel

                    GuiControl, 3:Show, DrawModeSpeedTitle
                    GuiControl, 3:Show, drawModeSpeed
                    GuiControl, 3:Show, DrawModeSpeedLabel
                }

                else if (tab = "Keys")
                {
                    GuiControl, 3:Show, PauseBindTitle
                    GuiControl, 3:Show, pauseBindDisplay
                    GuiControl, 3:Show, RecordPauseBindButton

                    GuiControl, 3:Show, SandboxBindTitle
                    GuiControl, 3:Show, sandboxBindDisplay
                    GuiControl, 3:Show, RecordSandboxBindButton

                    GuiControl, 3:Show, DrawBindTitle
                    GuiControl, 3:Show, drawBindDisplay
                    GuiControl, 3:Show, RecordDrawBindButton

                    GuiControl, 3:Show, PositionBindTitle
                    GuiControl, 3:Show, positionBindDisplay
                    GuiControl, 3:Show, RecordPositionBindButton
                }

                else if (tab = "Other")
                {
                    GuiControl, 3:Show, SelectedFontTitle
                    GuiControl, 3:Show, selectedFont
                }
            }

        ;/// Tab Logic \\\


        ;\\\ Toggles ///

            QuickOptionsToggle:
                global quickOptionsConfirmPending

                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 6)
                {
                    if (!quickOptions)
                    {
                        if (!quickOptionsConfirmPending)
                        {
                            quickOptionsConfirmPending := true

                            GuiControl, 6:, QuickOptions, 1
                            quickOptions := 1

                            MouseGetPos, mouseX, mouseY
                            ToolTip, Are you sure you want to disable Quick Options?, % mouseX + 15, % mouseY + 15

                            SetTimer, QuickOptionsConfirmTimeout, -5000

                            return
                        }
                        else
                        {
                            quickOptionsConfirmPending := false

                            SetTimer, QuickOptionsConfirmTimeout, Off
                            ToolTip
                        }
                    }
                    else
                    {
                        quickOptionsConfirmPending := false

                        SetTimer, QuickOptionsConfirmTimeout, Off
                        ToolTip
                    }
                }

                if (A_Gui = 3)
                    GuiControl, 6:, QuickOptions, %quickOptions%
                else if (A_Gui = 6)
                    GuiControl, 3:, QuickOptions, %quickOptions%

                SaveSettings()
            return

            QuickOptionsConfirmTimeout:
                global quickOptionsConfirmPending

                quickOptionsConfirmPending := false
                ToolTip
            return


            SandboxTimerToggle:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:, sandboxTimer, %sandboxTimer%
                else if (A_Gui = 6)
                    GuiControl, 3:, sandboxTimer, %sandboxTimer%

                if (sandboxTimer)
                    SetTimer, CheckSandboxKey, 50
                else
                    SetTimer, CheckSandboxKey, Off

                SaveSettings()
            return

            PauseTooltipToggle:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:, showPausedTooltip, %showPausedTooltip%
                else if (A_Gui = 6)
                    GuiControl, 3:, showPausedTooltip, %showPausedTooltip%

                SaveSettings()
                PrinterStateManager("ArrasFocus")
            return

            UnpausedTooltipToggle:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:, ShowUnpausedTooltip, %showUnpausedTooltip%
                else if (A_Gui = 6)
                    GuiControl, 3:, ShowUnpausedTooltip, %showUnpausedTooltip%

                SaveSettings()
                PrinterStateManager("ArrasFocus")
            return

            PauseAfterPrintToggle:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:, PauseAfterPrint, %pauseAfterPrint%
                else if (A_Gui = 6)
                    GuiControl, 3:, PauseAfterPrint, %pauseAfterPrint%

                SaveSettings()
            return

            PauseOnUserInputToggle:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:, PauseOnUserInput, %pauseOnUserInput%
                else if (A_Gui = 6)
                    GuiControl, 3:, PauseOnUserInput, %pauseOnUserInput%

                SaveSettings()
            return

            DoubleTapToPrintToggle:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:, doubleTapToPrint, %doubleTapToPrint%
                else if (A_Gui = 6)
                    GuiControl, 3:, doubleTapToPrint, %doubleTapToPrint%

                if (!doubleTapToPrint)
                    ClearDoubleTapPending()

                SaveSettings()
            return

            DeleteAfterPrintToggle:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:, deleteAfterPrint, %deleteAfterPrint%
                else if (A_Gui = 6)
                    GuiControl, 3:, deleteAfterPrint, %deleteAfterPrint%

                SaveSettings()
            return

            BlockPhysicalInputToggle:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:, blockPhysicalInput, %blockPhysicalInput%
                else if (A_Gui = 6)
                    GuiControl, 3:, blockPhysicalInput, %blockPhysicalInput%

                SaveSettings()
            return

        ;/// Toggles \\\


        ;\\\ Sliders ///

            OrbCountChange:
                Gui, 3:Submit, NoHide
                GuiControl, 3:, OrbCountLabel, %orbCount%

                if (orbCount = 1)
                {
                    GuiControl, 3:Disable, deleteAfterPrint
                    GuiControl, 6:Disable, deleteAfterPrint
                }
                else
                {
                    GuiControl, 3:Enable, deleteAfterPrint
                    GuiControl, 6:Enable, deleteAfterPrint
                }

                SaveSettings()
            return

            PrintSpeedChange:
                Gui, 3:Submit, NoHide
                printSpeed := Round(printSpeed / 50) * 50
                GuiControl, 3:, printSpeed, %printSpeed%
                GuiControl, 3:, PrintSpeedLabel, % FormatMsLabel(printSpeed)
                SaveSettings()
            return

            PrintDelayChange:
                Gui, 3:Submit, NoHide
                printDelay := Round(printDelay / 200) * 200
                GuiControl, 3:, printDelay, %printDelay%
                GuiControl, 3:, PrintDelayLabel, % FormatMsLabel(printDelay)
                SaveSettings()
            return

            DrawModeSpeedChange:
                Gui, 3:Submit, NoHide
                drawModeSpeed := Round(drawModeSpeed / 50) * 50
                GuiControl, 3:, drawModeSpeed, %drawModeSpeed%
                GuiControl, 3:, DrawModeSpeedLabel, % FormatMsLabel(drawModeSpeed)
                SaveSettings()
            return

            FormatMsLabel(ms)
            {
                seconds := Round(ms / 1000, 3)
                seconds := RegExReplace(seconds, "0+$")
                seconds := RegExReplace(seconds, "\.$")
                return ms . "ms (" . seconds . "s)"
            }

        ;/// Sliders \\\


        ;\\\ Custom Binds ///

            RecordPauseBind:
                StartBindRecording("pauseBind")
            return

            RecordSandboxBind:
                StartBindRecording("sandboxBind")
            return

            RecordDrawBind:
                StartBindRecording("drawBind")
            return

            RecordPositionBind:
                StartBindRecording("positionBind")
            return


            StartBindRecording(target)
            {
                global recordingTarget, recordingCapturedKeys, recordingCapturedSet
                global recordingPreviousDown, recordingKeyNames, keys

                recordingTarget := target
                recordingCapturedKeys := []
                recordingCapturedSet := {}
                recordingPreviousDown := {}

                recordingKeyNames := StrSplit(keys, "|")
                recordingKeyNames.Push("LButton")
                recordingKeyNames.Push("RButton")
                recordingKeyNames.Push("MButton")

                controlName := target . "Display"
                GuiControl, 3:, %controlName%, Press a key...

                SetTimer, CaptureBind, 10
            }

            CaptureBind:
                currentDown := []
                newDown := {}

                for index, keyName in recordingKeyNames
                {
                    if (keyName = "Alt" || keyName = "Ctrl")
                        continue

                    if GetKeyState(keyName, "P")
                    {
                        currentDown.Push(keyName)
                        newDown[keyName] := true

                        if (!recordingPreviousDown.HasKey(keyName))
                        {
                            normalizedKey := NormalizeRecordedKey(keyName)

                            if (!recordingCapturedSet.HasKey(normalizedKey))
                            {
                                recordingCapturedKeys.Push(normalizedKey)
                                recordingCapturedSet[normalizedKey] := true
                            }
                        }
                    }
                }

                recordingPreviousDown := newDown

                if (recordingCapturedKeys.Length() > 2)
                {
                    CancelBindRecording()
                    MsgBox, 48, Key Recorder, % "Only one modifier and one regular key can be assigned together.", 6
                    return
                }

                if (currentDown.Length() = 0 && recordingCapturedKeys.Length() > 0)
                {
                    FinishBindRecording()
                }
            return

            FinishBindRecording()
            {
                global recordingTarget, recordingCapturedKeys

                SetTimer, CaptureBind, Off

                if (recordingCapturedKeys.Length() = 1)
                {
                    recordedBind := recordingCapturedKeys[1]
                }
                else if (recordingCapturedKeys.Length() = 2)
                {
                    firstKey := recordingCapturedKeys[1]
                    secondKey := recordingCapturedKeys[2]

                    if IsModifierKey(firstKey)
                    {
                        modifier := firstKey
                        regularKey := secondKey
                    }
                    else if IsModifierKey(secondKey)
                    {
                        modifier := secondKey
                        regularKey := firstKey
                    }
                    else
                    {
                        CancelBindRecording()
                        MsgBox, 48, Key Recorder, % "A two-key combination must contain one modifier key and one regular key.", 6
                        return
                    }

                    prefix := GetModifierPrefix(modifier)

                    if (prefix = "")
                    {
                        CancelBindRecording()
                        return
                    }

                    recordedBind := prefix . regularKey
                }
                else
                {
                    CancelBindRecording()
                    return
                }
                if (RegExMatch(recordedBind, "i)^[a-z0-9]$"))
                {
                    CancelBindRecording()
                    MsgBox, 48, Key Recorder, % "Letters and numbers cannot be assigned as standalone custom keys.`n`nPlease use Ctrl, Shift or Alt together with the desired key.", 6
                    return
                }

                target := recordingTarget
                recordingTarget := ""

                ApplyRecordedBind(target, recordedBind)
            }

            CancelBindRecording()
            {
                global recordingTarget, pauseBind, sandboxBind, drawBind, positionBind

                SetTimer, CaptureBind, Off

                target := recordingTarget
                recordingTarget := ""

                if (target = "")
                    return

                if (target = "pauseBind")
                    oldBind := pauseBind
                else if (target = "sandboxBind")
                    oldBind := sandboxBind
                else if (target = "drawBind")
                    oldBind := drawBind
                else if (target = "positionBind")
                    oldBind := positionBind

                controlName := target . "Display"
                displayText := FormatBindDisplay(oldBind)

                GuiControl, 3:, %controlName%, %displayText%
            }

            ApplyRecordedBind(target, recordedBind)
            {
                global pauseBind, sandboxBind, drawBind, positionBind
                global selectedPauseBind, selectedDrawBind, selectedPositionBind

                if (target = "pauseBind")
                {
                    if (selectedPauseBind != "")
                    {
                        Hotkey, IfWinActive, arras.io
                        Hotkey, % "$*" . selectedPauseBind, Off
                        Hotkey, IfWinActive
                    }

                    pauseBind := recordedBind
                    selectedPauseBind := recordedBind

                    Hotkey, IfWinActive, arras.io
                    Hotkey, % "$*" . selectedPauseBind, PrinterPauseHotkey, On P10
                    Hotkey, IfWinActive
                }
                else if (target = "sandboxBind")
                {
                    sandboxBind := recordedBind
                }
                else if (target = "drawBind")
                {
                    if (selectedDrawBind != "")
                    {
                        Hotkey, IfWinActive, arras.io
                        Hotkey, %selectedDrawBind%, Off
                        Hotkey, IfWinActive
                    }

                    drawBind := recordedBind
                    selectedDrawBind := recordedBind

                    Hotkey, IfWinActive, arras.io
                    Hotkey, %selectedDrawBind%, DrawingModeHotkey, On
                    Hotkey, IfWinActive
                }
                else if (target = "positionBind")
                {
                    if (selectedPositionBind != "")
                    {
                        Hotkey, IfWinActive, arras.io
                        Hotkey, %selectedPositionBind%, Off
                        Hotkey, IfWinActive
                    }

                    positionBind := recordedBind
                    selectedPositionBind := recordedBind

                    Hotkey, IfWinActive, arras.io
                    Hotkey, %selectedPositionBind%, SetPrintPosition, On
                    Hotkey, IfWinActive
                }

                controlName := target . "Display"
                displayText := FormatBindDisplay(recordedBind)

                GuiControl, 3:, %controlName%, %displayText%

                SaveSettings()

                MsgBox, 64, Key Recorder, % "Key assigned: " displayText, 1.5
            }

            NormalizeRecordedKey(keyName)
            {
                StringLower, lowerKey, keyName

                if (lowerKey = "lshift")
                    return "LShift"
                if (lowerKey = "rshift")
                    return "RShift"
                if (lowerKey = "lctrl")
                    return "LCtrl"
                if (lowerKey = "rctrl")
                    return "RCtrl"
                if (lowerKey = "lalt")
                    return "LAlt"
                if (lowerKey = "ralt")
                    return "RAlt"
                if (lowerKey = "lwin")
                    return "LWin"
                if (lowerKey = "rwin")
                    return "RWin"

                return keyName
            }

            IsModifierKey(keyName)
            {
                return RegExMatch(keyName, "i)^(LShift|RShift|LCtrl|RCtrl|LAlt|RAlt|LWin|RWin)$")
            }

            GetModifierPrefix(modifier)
            {
                if RegExMatch(modifier, "i)^L?Ctrl$|^RCtrl$")
                    return "^"

                if RegExMatch(modifier, "i)^L?Alt$|^RAlt$")
                    return "!"

                if RegExMatch(modifier, "i)^L?Shift$|^RShift$")
                    return "+"

                if RegExMatch(modifier, "i)^L?Win$|^RWin$")
                    return "#"

                return ""
            }

            FormatBindDisplay(bind)
            {
                if RegExMatch(bind, "^([!^+#])(.+)$", match)
                {
                    if (match1 = "^")
                        modifierName := "Ctrl"
                    else if (match1 = "!")
                        modifierName := "Alt"
                    else if (match1 = "+")
                        modifierName := "Shift"
                    else if (match1 = "#")
                        modifierName := "Win"

                    return modifierName . " + " . match2
                }

                if (bind = "LShift")
                    return "Left Shift"
                if (bind = "RShift")
                    return "Right Shift"
                if (bind = "LCtrl")
                    return "Left Ctrl"
                if (bind = "RCtrl")
                    return "Right Ctrl"
                if (bind = "LAlt")
                    return "Left Alt"
                if (bind = "RAlt")
                    return "Right Alt"
                if (bind = "LWin")
                    return "Left Win"
                if (bind = "RWin")
                    return "Right Win"

                return bind
            }

            IsBindHeld(bind)
            {
                if RegExMatch(bind, "^([!^+#])(.+)$", match)
                {
                    baseKeyHeld := GetKeyState(match2, "P")

                    if (!baseKeyHeld)
                        return false

                    if (match1 = "^")
                        return GetKeyState("LCtrl", "P") || GetKeyState("RCtrl", "P")

                    if (match1 = "!")
                        return GetKeyState("LAlt", "P") || GetKeyState("RAlt", "P")

                    if (match1 = "+")
                        return GetKeyState("LShift", "P") || GetKeyState("RShift", "P")

                    if (match1 = "#")
                        return GetKeyState("LWin", "P") || GetKeyState("RWin", "P")
                }

                return GetKeyState(bind, "P")
            }

        ;/// Custom Binds \\\


        ;\\\ Drop-Down-Lists ///

            ProfileSelect:
                Gui, %A_Gui%:Submit, NoHide

                if (profileChoice = profileName1)
                    requestedProfile := "Profile 1"
                else if (profileChoice = profileName2)
                    requestedProfile := "Profile 2"
                else if (profileChoice = profileName3)
                    requestedProfile := "Profile 3"
                else
                    return

                SwitchProfile(requestedProfile)

                RefreshProfileControls()
                RefreshProfileNames()

                GuiControl, 3:, profileNameInput, % GetCurrentProfileName()
            return

            FontSelect:
                Gui, %A_Gui%:Submit, NoHide

                if (A_Gui = 3)
                    GuiControl, 6:ChooseString, selectedFont, %selectedFont%
                else if (A_Gui = 6)
                    GuiControl, 3:ChooseString, selectedFont, %selectedFont%
                SaveSettings()
            return

        ;/// Drop-Down-Lists \\\


        ;\\\ Other Logic ///

            StartupState:
                Gui, %A_Gui%:Submit, NoHide

                if (startPaused = "Paused")
                    startPaused := "Unpaused"
                else
                    startPaused := "Paused"

                GuiControl, 3:, startPaused, %startPaused%
                GuiControl, 6:, startPaused, %startPaused%

                SaveSettings()
            return

        ;/// Other Logic \\\

    ;//// Options GUI \\\\


    ;\\\\ Tooltip GUI ////
    
        CreatePrinterStatusGUI()
            {
                global statusGuiX, statusGuiY, PrinterStatusText, statusGuiHwnd

                Gui, 4:+AlwaysOnTop -Caption +ToolWindow +E0x08000000
                Gui, 4:+LabelGui4
                Gui, 4:Color, FFFFFF
                Gui, 4:Font, s12 Norm, Calibri
                Gui, 4:Add, Text, vPrinterStatusText x3 y6 w134 h23 Center BackgroundTrans, Script Paused
                Gui, 4:Show, x%statusGuiX% y%statusGuiY% w140 h35 Hide NoActivate
                Gui, 4:+LastFound

                WinSet, Region, 0-0 W140 H35 R17-17

                Gui, 4:+HwndstatusGuiHwnd

                OnMessage(0x201, "Gui4Drag")
                OnMessage(0x232, Func("Gui4MoveFinished"))
            }

            Gui4Drag(wParam, lParam, msg, hwnd)
            {
                PostMessage, 0xA1, 2
            }

            Gui4MoveFinished(wParam, lParam, msg, hwnd)
            {
                global statusGuiX, statusGuiY, statusGuiHwnd

                if (hwnd != statusGuiHwnd)
                    return

                Gui, 4:+LastFound
                Gui, 4:Show
                WinGetPos, statusGuiX, statusGuiY
                SaveSettings()
            }
        return

    ;//// Tooltip GUI \\\\


    ;\\\\ Changelog GUI ////

        ShowUpdates:
            Gui, 5:Destroy
            Gui, 5:Font, s11 Norm, Calibri

            Gui, 5:Color, F2F2F2

            Gui, 5:Add, ListBox, x10 y5 w260 h530 vSelectedUpdate gUpdateSelected AltSubmit,
            (LTrim
            v3.4.0 - 9 of Dezember 2026 |
            v3.3.1 - 29 of November 2026 |
            v3.3.0 - 27 of November 2026 |
            v3.2.5 - 25 of November 2026 |
            v3.2.4 - 20 of November 2026 |
            v3.2.3 - 17 of November 2026 |
            v3.2.2 - 14 of November 2026 |
            v3.2.1 - 13 of November 2026 |
            v3.2.1 - 19 of October 2026 |
            v3.2.1 - 15 of October 2026 |
            v3.2.1 - 14 of October 2026 |
            )

            Gui, 5:Font, s11 Norm, Calibri
            Gui, 5:Add, Edit, x+5 y5 w640 h526 ReadOnly Multi WantTab VScroll vUpdateContent
            GuiControl, 5:+Background000000, UpdateContent

            Gui, 5:Show, w925 h540, Changelog

            GuiControl, 5:Choose, SelectedUpdate, 1
            Gosub, UpdateSelected
        Return


        UpdateSelected:
            Gui, 5:Submit, NoHide
            SelectedUpdate := 12 - SelectedUpdate

            if (SelectedUpdate = 11)
            {
                UpdateText =
                (LTrim
                Changelog, 9 of Dezember, 2026 - v3.4.0
                --------------------------------------------------

                - Overhauled the Options screen to be way cleaner and use category tabs to better differenciate between the different options.

                - Added an option that if enabled, deletes the left-over orbs after printing, whenever orb amount is higher than 1, this option is off by default.

                - Added an option that if enabled, blocks key input from the user while printing, this option is on by default.

                - Added F1 as a default key for bringing up the Main Menu.

                - Added F2 as a default key for bringing up the Options screen.

                - Changed the default print position key from F2 to F3.

                - Changed the Help Menu to reflect the F1 and F2 key additions.

                - Changed the default Quick Options screen's coordinates to fit the new additions.

                - Changed the dates in the Changelog screen to have a more fitting format.

                - Changed the key registering to not allow A-Z and 0-9, since those are the main in-game interaction keys.

                - Fixed a bug related to the period key "." not actually doing anything.

                - Changed large parts of the scripts formatting and cleaned up obselete code.
                )
            }
            else if (SelectedUpdate = 10)
            {
                UpdateText =
                (LTrim
                Changelog, 29 of November, 2026 - v3.3.1
                --------------------------------------------------

                - Profile Names can now be renamed. simply go to the options screen, have the profile you want to rename selected and then replace it with the name inside the text box to the right of the drop-down-list.

                - Fixed a bug related to the Quick Options GUI not expanding/collapsing correctly.

                - Added seconds as a unit of measurement for the sliders that use ms.

                - Added a slider option that lets you choose the speed of Drawing Mode.

                - Orb amount now also controls how many orbs get placed per point for Drawing Mode.

                - Code clean-up and such.
                )
            }
            else if (SelectedUpdate = 9)
            {
                UpdateText =
                (LTrim
                Changelog, 27 of November, 2026 - v3.3.0
                --------------------------------------------------

                - Added Quick Options! Featuring the most usefull options displayed neatly and compact right on your in-game screen, without needing to go to the options every time. (its even collapseable via the arrow!)

                - Added Profiles to the options, the maximum amount of custom profiles is 3. (please delete any old/left-over settings file if you havent already, or keep it stored elsewhere. any settings file below v3.3.0 from now on, will break with any version above v3.3.0.)

                - Added a slider option that lets you choose the amount of delay before printing.

                - Added an option that if enabled, requires you to double-tap the key you want to press within 5 seconds (otherwise it cancels), to print something, this option is off by default.

                - Changed the Startup State to be a click-toggle-button instead of a drop-down-list, since there will only ever be 2 modes.

                - Updated the Help Screen to display the correct amount of special characters and the correct Default Key info.

                - Updated the names/labels for a few options to be more straight-forward and changed the Gui elements sizes for more accessibility.

                - Reformatted a few parts of the script again and did some clean-up.
                )
            }
            else if (SelectedUpdate = 8)
            {
                UpdateText =
                (LTrim
                Changelog, 25 of November, 2026 - v3.2.5
                --------------------------------------------------

                - Reworked how the key selection happens, so its easier to choose what key you want to use, key combos up to 2 are now possible. (it was NOT easy to create though, that much ill say...)

                - Fixed a bug related to the "Pause if key pressed while printing" option that would permanently softlock the script into a brocken state, and could only be fixed by reloading it.

                - All characters that are producable via the keyboard are now fully supported by the script.

                - Reformatted a few parts of the script and updated some calls/handlers.
                )
            }
            else if (SelectedUpdate = 7)
            {
                UpdateText =
                (LTrim
                Changelog, 20 of November, 2026 - v3.2.4
                --------------------------------------------------

                - All previous versions of the script are now available over on github (go to discord for the link)

                - Reworked the pausing/unpausing of the script to not be dependant on suspend anymore

                - Added 2 new printable, special characters

                - Updated the changelog screen for easier navigation
                )
            }
            else if (SelectedUpdate = 6)
            {
                UpdateText =
                (LTrim
                Changelog, 17 of November, 2026 - v3.2.3
                --------------------------------------------------

                - Added an option that pauses the script if any key is pressed while printing, this option is on by default (Very useful for situations where you forgot to pause the script and it accidentally prints)

                - Fixed a bug related to the script keys being active while outside of arras.io and interfering with user input

                - Updated the main menu and options screen to better fit their intended purpose

                - Reformatted the entire script to be very clean and readable (The best thing to use for reading the code is Visual Studio Code and its AHK addon)
                )
            }
            else if (SelectedUpdate = 5)
            {
                UpdateText =
                (LTrim
                Changelog, 14 of November, 2026 - v3.2.2
                --------------------------------------------------

                - Added an option that lets you choose if you want the script to pause after every print, this option is on by default

                - Added 5 new printable, special characters

                - Fixed a bug where you couldn't set the printing position when the script is paused

                - Changed the key for setting the printing position to support custom keys (defaults to F2)

                - Changed the key for starting/stopping drawing mode to support custom keys (defaults to F4)

                - Cleaned up the code a bit
                )
            }
            else if (SelectedUpdate = 4)
            {
                UpdateText =
                (LTrim
                Changelog, 13 of November, 2026 - v3.2.1
                --------------------------------------------------

                - Changed the options screen to fit better with the new options

                - Added the option to choose on which mode the script starts on (paused/unpaused)

                - Drawing mode is now fully integrated into the scripts pausing/canceling functions and not just its stand-alone thing

                - Added 10 new printable, special characters

                - Fixed some characters not printing correctly due to newer arras.io updates

                - Fixed an issue related to the custom pause key not actually pausing/unpausing and canceling correctly

                - Cleaned up the code a bit
                )
            }
            else if (SelectedUpdate = 3)
            {
                UpdateText =
                (LTrim
                Changelog, 19 of October, 2026 - v3.2.0
                --------------------------------------------------

                - Added a setting to the options to adjust the printing speed

                - Overhauled most of the printing sequences to be more efficient, accurate and easier to use

                - Changed the start-up state so that the script now starts in paused mode

                - Added full legacy font support to all letters, A-Z and numbers, 0-9

                - Added 6 new printable, special characters

                - Organized the code a bit more
                )
            }
            else if (SelectedUpdate = 2)
            {
                UpdateText =
                (LTrim
                Changelog, 15 of October, 2026 - v3.1.1
                --------------------------------------------------

                - Fixed some minor spelling mistakes

                - Cleaned up the code a bit

                - Added a quick guide to the help menu on how to print
                )
            }
            else if (SelectedUpdate = 1)
            {
                UpdateText =
                (LTrim
                Changelog, 14 of October, 2026 - v3.1.0
                --------------------------------------------------

                - Changed the main menu screen layout

                - Changed the info text in the help menu to fit the current build

                - Added a changelog

                - Added 6 new printable, special characters

                - Added options and their corresponding File

                - Changed the way the tooltip is displayed for better control via the options

                - The tooltip can now be moved by simply left-click-dragging it

                - Added another tooltip mode for when the script is unpaused

                - The tooltip modes can now be individually toggled

                - Added the option to make the chosen sandbox key pause the script while holding it down

                - Added the option to adjust the amount of orbs used in a print

                - Added the option to set a custom printing position using F2

                - Added a sneak peek for an upcoming feature in v3.2.0
                )
            }

            GuiControl, 5:, UpdateContent, %UpdateText%
        Return


        CloseUpdates:
            Gui, 5:Destroy
        Return

    ;//// Changelog GUI \\\\


    ;\\\\ Quick Options GUI ////

        CreateQuickOptionsGUI()
        {
            global quickOptionsGuiX, quickOptionsGuiY, sandboxTimer, showPausedTooltip, showUnpausedTooltip, pauseAfterPrint, pauseOnUserInput, quickOptions, selectedProfile
            global quickOptionsConfirmPending, quickOptionsCollapse, quickOptionsCollapseButton, selectedFont, startPaused, doubleTapToPrint, quickOptionsGuiHwnd, deleteAfterPrint
            global blockPhysicalInput

            QOGheight := 340

            Gui, 6:Destroy
            quickOptionsGuiInitialized := false

            Gui, 6:+AlwaysOnTop -Caption +ToolWindow +E0x08000000
            Gui, 6:+LabelGui6
            Gui, 6:Color, FFFFFF
            Gui, 6:+HwndquickOptionsGuiHwnd
            Gui, 6:Font, s12 Norm, Calibri

            Gui, 6:Add, Button, vQuickOptionsCollapseButton gQuickOptionsCollapse x270 y3 w25 h24, ▼

            Gui, 6:Add, DropDownList, vprofileChoice gProfileSelect x15 y10 w180, %profileName1%|%profileName2%|%profileName3%
            if (selectedProfile = "Profile 1")
                GuiControl, 6:Choose, profileChoice, 1
            else if (selectedProfile = "Profile 2")
                GuiControl, 6:Choose, profileChoice, 2
            else if (selectedProfile = "Profile 3")
                GuiControl, 6:Choose, profileChoice, 3

            Gui, 6:Font, s12 Bold, Calibri
            Gui, 6:Add, CheckBox, vQuickOptions gQuickOptionsToggle Checked%quickOptions% x15 y+7, Show Quick Options Gui

            Gui, 6:Font, s12 Norm, Calibri
            Gui, 6:Add, CheckBox, vsandboxTimer gSandboxTimerToggle Checked%sandboxTimer% x15 y+15, Pause Script while holding Sandbox Key
            Gui, 6:Add, CheckBox, vshowPausedTooltip gPauseTooltipToggle Checked%showPausedTooltip% x15 y+5, Show "Script Paused" tooltip
            Gui, 6:Add, CheckBox, vShowUnpausedTooltip gUnpausedTooltipToggle Checked%showUnpausedTooltip% x15 y+5, Show "Script Unpaused" tooltip
            Gui, 6:Add, CheckBox, vPauseAfterPrint gPauseAfterPrintToggle Checked%pauseAfterPrint% x15 y+5, Pause script after each print
            Gui, 6:Add, CheckBox, vPauseOnUserInput gPauseOnUserInputToggle Checked%pauseOnUserInput% x15 y+5, Pause if key pressed while printing
            Gui, 6:Add, CheckBox, vdoubleTapToPrint gDoubleTapToPrintToggle Checked%doubleTapToPrint% x15 y+5, Double-Tap to print
            Gui, 6:Add, CheckBox, vdeleteAfterPrint gDeleteAfterPrintToggle Checked%deleteAfterPrint% x15 y+5, Delete after print
            if (orbCount = 1)
                GuiControl, 6:Disable, deleteAfterPrint
            Gui, 6:Add, CheckBox, vblockPhysicalInput gBlockPhysicalInputToggle Checked%blockPhysicalInput% x15 y+5, Block Input when printing


            Gui, 6:Add, Text, x15 y+10, Character Font
            Gui, 6:Add, Text, x190 yp, Startup State

            Gui, 6:Add, DropDownList, vselectedFont gFontSelect x20 y+5 w140, Default Font|Legacy Font
            GuiControl, 6:ChooseString, selectedFont, %selectedFont%

            Gui, 6:Add, Button, vstartPaused gStartupState x185 yp w93 h30, %startPaused%


            Gui, 6:Show, x%quickOptionsGuiX% y%quickOptionsGuiY% w300 h%QOGheight% Hide NoActivate
            Gui, 6:+LastFound
            WinSet, Region, 0-0 W300 H%QOGheight% R17-17

            OnMessage(0x201, "Gui6Drag")
            OnMessage(0x232, Func("Gui6MoveFinished"))
        }
        return


        Gui6Drag(wParam, lParam, msg, hwnd)
            {
                PostMessage, 0xA1, 2
            }

        Gui6MoveFinished(wParam, lParam, msg, hwnd)
        {
            global quickOptionsGuiX, quickOptionsGuiY, quickOptionsGuiHwnd, quickOptionsCollapsed

            if (hwnd != quickOptionsGuiHwnd)
                return

            WinGetPos, actualX, actualY

            if (quickOptionsCollapsed)
                quickOptionsGuiX := actualX - 270
            else
                quickOptionsGuiX := actualX

            quickOptionsGuiY := actualY

            SaveSettings()
        }
        return


        QuickOptionsCollapse:
            global quickOptionsCollapsed, quickOptionsGuiX, quickOptionsGuiY, QOGheight

            Gui, 6:+LastFound
            WinGetPos, guiX, guiY, guiW, guiH

            if (!quickOptionsCollapsed)
            {
                quickOptionsCollapsed := true

                collapsedX := quickOptionsGuiX + 270
                collapsedY := quickOptionsGuiY

                GuiControl, 6:Hide, QuickOptions
                GuiControl, 6:Hide, sandboxTimer
                GuiControl, 6:Hide, showPausedTooltip
                GuiControl, 6:Hide, ShowUnpausedTooltip
                GuiControl, 6:Hide, PauseAfterPrint
                GuiControl, 6:Hide, PauseOnUserInput
                GuiControl, 6:Hide, SelectedFont
                GuiControl, 6:Hide, StartPaused
                GuiControl, 6:Hide, DoubleTapToPrint
                GuiControl, 6:Hide, profileChoice
                GuiControl, 6:Hide, deleteAfterPrint
                GuiControl, 6:Hide, blockPhysicalInput

                GuiControl, 6:, QuickOptionsCollapseButton, ▲
                GuiControl, 6:Move, QuickOptionsCollapseButton, x3 y3 w24 h24

                WinMove, ahk_id %quickOptionsGuiHwnd%,, %collapsedX%, %collapsedY%, 30, 30

                WinSet, Region, 0-0 W30 H30 R10-10
            }
            else
            {
                quickOptionsCollapsed := false

                guiX := quickOptionsGuiX
                guiY := quickOptionsGuiY

                GuiControl, 6:, QuickOptionsCollapseButton, ▼
                GuiControl, 6:Move, QuickOptionsCollapseButton, x270 y3 w25 h24

                WinMove, ahk_id %quickOptionsGuiHwnd%,, %guiX%, %guiY%, 300, %QOGheight%

                WinSet, Region, 0-0 W300 H%QOGheight% R17-17

                GuiControl, 6:Show, QuickOptions
                GuiControl, 6:Show, sandboxTimer
                GuiControl, 6:Show, showPausedTooltip
                GuiControl, 6:Show, ShowUnpausedTooltip
                GuiControl, 6:Show, PauseAfterPrint
                GuiControl, 6:Show, PauseOnUserInput
                GuiControl, 6:Show, SelectedFont
                GuiControl, 6:Show, StartPaused
                GuiControl, 6:Show, DoubleTapToPrint
                GuiControl, 6:Show, profileChoice
                GuiControl, 6:Show, deleteAfterPrint
                GuiControl, 6:Show, blockPhysicalInput
            }
        return

    ;//// Quick Options GUI \\\\

;///// Guis \\\\\



;\\\\\ Functions /////

    ;\\\\ Options ////

        ;\\\ Settings Logic ///

            LoadSettings()
            {
                global settingsFile, selectedProfile
                global quickOptions, statusGuiX, statusGuiY, quickOptionsGuiX, quickOptionsGuiY

                IniRead, selectedProfile, %settingsFile%, Settings, Profile, Profile 1
                IniRead, quickOptions, %settingsFile%, Settings, QuickOptions, 1
                IniRead, statusGuiX, %settingsFile%, Settings, StatusGuiX, 60
                IniRead, statusGuiY, %settingsFile%, Settings, StatusGuiY, 800
                IniRead, quickOptionsGuiX, %settingsFile%, Settings, QuickOptionsGuiX, 1600
                IniRead, quickOptionsGuiY, %settingsFile%, Settings, QuickOptionsGuiY, 510

                quickOptions := (quickOptions = "1")

                if (selectedProfile != "Profile 1"
                    && selectedProfile != "Profile 2"
                    && selectedProfile != "Profile 3")
                    selectedProfile := "Profile 1"

                EnsureProfileDefaults("Profile 1")
                EnsureProfileDefaults("Profile 2")
                EnsureProfileDefaults("Profile 3")

                LoadProfileNames()

                LoadProfile(selectedProfile)

                SetProfileHotkeys("On")

                RegisterPhysicalBlockHotkeys()

                SaveSettings()
            }


            SaveSettings()
            {
                global settingsFile, selectedProfile, quickOptions, statusGuiX, statusGuiY, quickOptionsGuiX, quickOptionsGuiY, profileName1, profileName2, profileName3

                IniWrite, %selectedProfile%, %settingsFile%, Settings, Profile
                IniWrite, % quickOptions ? 1 : 0, %settingsFile%, Settings, QuickOptions
                IniWrite, %statusGuiX%, %settingsFile%, Settings, StatusGuiX
                IniWrite, %statusGuiY%, %settingsFile%, Settings, StatusGuiY
                IniWrite, %quickOptionsGuiX%, %settingsFile%, Settings, QuickOptionsGuiX
                IniWrite, %quickOptionsGuiY%, %settingsFile%, Settings, QuickOptionsGuiY

                SaveCurrentProfile()

                IniWrite, %profileName1%, %settingsFile%, Profile 1, ProfileName
                IniWrite, %profileName2%, %settingsFile%, Profile 2, ProfileName
                IniWrite, %profileName3%, %settingsFile%, Profile 3, ProfileName

                FormatSettingsIni()
            }

        ;/// Settings Logic \\\


        ;\\\ Profiles Logic ///

            SaveCurrentProfile()
            {
                global settingsFile, selectedProfile, pauseBind, sandboxBind, drawBind, positionBind, sandboxTimer, showPausedTooltip, showUnpausedTooltip, pauseAfterPrint, blockPhysicalInput
                global pauseOnUserInput, doubleTapToPrint, selectedFont, startPaused, printStartX, printStartY, orbCount, printSpeed, printDelay, drawModeSpeed, deleteAfterPrint

                IniWrite, %pauseBind%, %settingsFile%, %selectedProfile%, PauseKey
                IniWrite, %sandboxBind%, %settingsFile%, %selectedProfile%, SandboxKey
                IniWrite, %drawBind%, %settingsFile%, %selectedProfile%, DrawKey
                IniWrite, %positionBind%, %settingsFile%, %selectedProfile%, PrintPositionKey

                IniWrite, % sandboxTimer ? 1 : 0, %settingsFile%, %selectedProfile%, SandboxTimer
                IniWrite, % showPausedTooltip ? 1 : 0, %settingsFile%, %selectedProfile%, PauseTooltip
                IniWrite, % showUnpausedTooltip ? 1 : 0, %settingsFile%, %selectedProfile%, UnpausedTooltip
                IniWrite, % pauseAfterPrint ? 1 : 0, %settingsFile%, %selectedProfile%, PauseAfterPrint
                IniWrite, % pauseOnUserInput ? 1 : 0, %settingsFile%, %selectedProfile%, PauseOnUserInput
                IniWrite, % doubleTapToPrint ? 1 : 0, %settingsFile%, %selectedProfile%, DoubleTapToPrint
                IniWrite, % deleteAfterPrint ? 1 : 0, %settingsFile%, %selectedProfile%, deleteAfterPrint
                IniWrite, % blockPhysicalInput ? 1 : 0, %settingsFile%, %selectedProfile%, BlockPhysicalInput

                IniWrite, %selectedFont%, %settingsFile%, %selectedProfile%, Font
                IniWrite, %startPaused%, %settingsFile%, %selectedProfile%, StartupState

                IniWrite, %printStartX%, %settingsFile%, %selectedProfile%, PrintStartX
                IniWrite, %printStartY%, %settingsFile%, %selectedProfile%, PrintStartY
                IniWrite, %orbCount%, %settingsFile%, %selectedProfile%, OrbCount
                IniWrite, %printSpeed%, %settingsFile%, %selectedProfile%, PrintSpeed
                IniWrite, %printDelay%, %settingsFile%, %selectedProfile%, PrintDelay
                IniWrite, %drawModeSpeed%, %settingsFile%, %selectedProfile%, DrawModeSpeed
            }


            EnsureProfileDefaults(profileName)
            {
                global settingsFile

                IniRead, v, %settingsFile%, %profileName%, PauseKey, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, RCtrl, %settingsFile%, %profileName%, PauseKey

                IniRead, v, %settingsFile%, %profileName%, SandboxKey, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, ``, %settingsFile%, %profileName%, SandboxKey

                IniRead, v, %settingsFile%, %profileName%, DrawKey, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, F4, %settingsFile%, %profileName%, DrawKey

                IniRead, v, %settingsFile%, %profileName%, PrintPositionKey, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, F3, %settingsFile%, %profileName%, PrintPositionKey

                IniRead, v, %settingsFile%, %profileName%, SandboxTimer, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 0, %settingsFile%, %profileName%, SandboxTimer

                IniRead, v, %settingsFile%, %profileName%, PauseTooltip, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 1, %settingsFile%, %profileName%, PauseTooltip

                IniRead, v, %settingsFile%, %profileName%, UnpausedTooltip, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 1, %settingsFile%, %profileName%, UnpausedTooltip

                IniRead, v, %settingsFile%, %profileName%, PauseAfterPrint, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 1, %settingsFile%, %profileName%, PauseAfterPrint

                IniRead, v, %settingsFile%, %profileName%, PauseOnUserInput, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 1, %settingsFile%, %profileName%, PauseOnUserInput

                IniRead, v, %settingsFile%, %profileName%, DoubleTapToPrint, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 0, %settingsFile%, %profileName%, DoubleTapToPrint

                IniRead, v, %settingsFile%, %profileName%, Font, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, Default Font, %settingsFile%, %profileName%, Font

                IniRead, v, %settingsFile%, %profileName%, StartupState, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, Paused, %settingsFile%, %profileName%, StartupState

                IniRead, v, %settingsFile%, %profileName%, PrintStartX, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 707, %settingsFile%, %profileName%, PrintStartX

                IniRead, v, %settingsFile%, %profileName%, PrintStartY, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 484, %settingsFile%, %profileName%, PrintStartY

                IniRead, v, %settingsFile%, %profileName%, OrbCount, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 2, %settingsFile%, %profileName%, OrbCount

                IniRead, v, %settingsFile%, %profileName%, PrintSpeed, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 50, %settingsFile%, %profileName%, PrintSpeed

                IniRead, v, %settingsFile%, %profileName%, PrintDelay, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 200, %settingsFile%, %profileName%, PrintDelay

                IniRead, v, %settingsFile%, %profileName%, DrawModeSpeed, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 200, %settingsFile%, %profileName%, DrawModeSpeed

                IniRead, v, %settingsFile%, %profileName%, DeleteAfterPrint, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 0, %settingsFile%, %profileName%, DeleteAfterPrint

                IniRead, v, %settingsFile%, %profileName%, BlockPhysicalInput, __MISSING__
                if (v = "__MISSING__")
                    IniWrite, 0, %settingsFile%, %profileName%, BlockPhysicalInput
            }


            LoadProfile(profileName)
            {
                global settingsFile, pauseBind, sandboxBind, drawBind, positionBind, selectedPauseBind, selectedDrawBind, selectedPositionBind, sandboxTimer, showPausedTooltip
                global showUnpausedTooltip, pauseAfterPrint, pauseOnUserInput, doubleTapToPrint, selectedFont, startPaused, printStartX, printStartY, orbCount, printSpeed, blockPhysicalInput
                global printDelay, drawModeSpeed, deleteAfterPrint

                IniRead, pauseBind, %settingsFile%, %profileName%, PauseKey, RCtrl
                IniRead, sandboxBind, %settingsFile%, %profileName%, SandboxKey, ``
                IniRead, drawBind, %settingsFile%, %profileName%, DrawKey, F4
                IniRead, positionBind, %settingsFile%, %profileName%, PrintPositionKey, F3

                IniRead, sandboxTimer, %settingsFile%, %profileName%, SandboxTimer, 0
                IniRead, showPausedTooltip, %settingsFile%, %profileName%, PauseTooltip, 1
                IniRead, showUnpausedTooltip, %settingsFile%, %profileName%, UnpausedTooltip, 1
                IniRead, pauseAfterPrint, %settingsFile%, %profileName%, PauseAfterPrint, 1
                IniRead, pauseOnUserInput, %settingsFile%, %profileName%, PauseOnUserInput, 1
                IniRead, doubleTapToPrint, %settingsFile%, %profileName%, DoubleTapToPrint, 0
                IniRead, deleteAfterPrint, %settingsFile%, %profileName%, DeleteAfterPrint, 0
                IniRead, blockPhysicalInput, %settingsFile%, %profileName%, BlockPhysicalInput, 1

                sandboxTimer := (sandboxTimer = "1")
                showPausedTooltip := (showPausedTooltip = "1")
                showUnpausedTooltip := (showUnpausedTooltip = "1")
                pauseAfterPrint := (pauseAfterPrint = "1")
                pauseOnUserInput := (pauseOnUserInput = "1")
                doubleTapToPrint := (doubleTapToPrint = "1")
                deleteAfterPrint := (deleteAfterPrint = "1")
                blockPhysicalInput := (blockPhysicalInput = "1")

                IniRead, selectedFont, %settingsFile%, %profileName%, Font, Default Font
                IniRead, startPaused, %settingsFile%, %profileName%, StartupState, Paused

                IniRead, printStartX, %settingsFile%, %profileName%, PrintStartX, 707
                IniRead, printStartY, %settingsFile%, %profileName%, PrintStartY, 484
                IniRead, orbCount, %settingsFile%, %profileName%, OrbCount, 2
                IniRead, printSpeed, %settingsFile%, %profileName%, PrintSpeed, 50
                IniRead, printDelay, %settingsFile%, %profileName%, PrintDelay, 200
                iniRead, drawModeSpeed, %settingsFile%, %profileName%, DrawModeSpeed, 100

                selectedPauseBind := pauseBind
                selectedDrawBind := drawBind
                selectedPositionBind := positionBind
            }


            SetProfileHotkeys(state)
            {
                global pauseBind, drawBind, positionBind

                Hotkey, IfWinActive, arras.io

                if (pauseBind != "")
                {
                    pauseHotkey := "$*" . pauseBind

                    if (state = "On")
                        Hotkey, %pauseHotkey%, PrinterPauseHotkey, On P10
                    else
                        Hotkey, %pauseHotkey%, Off
                }

                if (drawBind != "")
                {
                    if (state = "On")
                        Hotkey, %drawBind%, DrawingModeHotkey, On
                    else
                        Hotkey, %drawBind%, Off
                }

                if (positionBind != "")
                {
                    if (state = "On")
                        Hotkey, %positionBind%, SetPrintPosition, On
                    else
                        Hotkey, %positionBind%, Off
                }

                Hotkey, IfWinActive
            }


            SwitchProfile(newProfile)
            {
                global selectedProfile

                if (newProfile = selectedProfile)
                    return

                if (newProfile != "Profile 1"
                    && newProfile != "Profile 2"
                    && newProfile != "Profile 3")
                    return

                SaveSettings()

                SetProfileHotkeys("Off")

                selectedProfile := newProfile
                LoadProfile(selectedProfile)

                if (sandboxTimer)
                    SetTimer, CheckSandboxKey, 50
                else
                    SetTimer, CheckSandboxKey, Off

                ClearDoubleTapPending()

                SetProfileHotkeys("On")

                SaveSettings()
            }


            RefreshProfileControls()
            {
                global selectedProfile, sandboxTimer, showPausedTooltip, showUnpausedTooltip, pauseAfterPrint, pauseOnUserInput, doubleTapToPrint, selectedFont, startPaused, blockPhysicalInput
                global orbCount, printSpeed, printDelay, drawModeSpeed, pauseBind, sandboxBind, drawBind, positionBind, deleteAfterPrint

                GuiControl, 3:ChooseString, profileChoice, %selectedProfile%

                GuiControl, 3:, sandboxTimer, %sandboxTimer%
                GuiControl, 3:, showPausedTooltip, %showPausedTooltip%
                GuiControl, 3:, ShowUnpausedTooltip, %showUnpausedTooltip%
                GuiControl, 3:, PauseAfterPrint, %pauseAfterPrint%
                GuiControl, 3:, PauseOnUserInput, %pauseOnUserInput%
                GuiControl, 3:, doubleTapToPrint, %doubleTapToPrint%
                GuiControl, 3:, deleteAfterPrint, %deleteAfterPrint%
                GuiControl, 3:, blockPhysicalInput, %blockPhysicalInput%

                GuiControl, 3:, orbCount, %orbCount%
                GuiControl, 3:, OrbCountLabel, %orbCount%

                if (orbCount = 1)
                {
                    GuiControl, 3:Disable, deleteAfterPrint
                    GuiControl, 6:Disable, deleteAfterPrint
                }
                else
                {
                    GuiControl, 3:Enable, deleteAfterPrint
                    GuiControl, 6:Enable, deleteAfterPrint
                }

                GuiControl, 3:, printSpeed, %printSpeed%
                GuiControl, 3:, PrintSpeedLabel, % FormatMsLabel(printSpeed)

                GuiControl, 3:, printDelay, %printDelay%
                GuiControl, 3:, PrintDelayLabel, % FormatMsLabel(printDelay)

                GuiControl, 3:, drawModeSpeed, %drawModeSpeed%
                GuiControl, 3:, DrawModeSpeedLabel, % FormatMsLabel(drawModeSpeed)

                GuiControl, 3:, startPaused, %startPaused%

                pauseBindDisplay := FormatBindDisplay(pauseBind)
                sandboxBindDisplay := FormatBindDisplay(sandboxBind)
                drawBindDisplay := FormatBindDisplay(drawBind)
                positionBindDisplay := FormatBindDisplay(positionBind)

                GuiControl, 3:, pauseBindDisplay, %pauseBindDisplay%
                GuiControl, 3:, sandboxBindDisplay, %sandboxBindDisplay%
                GuiControl, 3:, drawBindDisplay, %drawBindDisplay%
                GuiControl, 3:, positionBindDisplay, %positionBindDisplay%

                GuiControl, 3:ChooseString, selectedFont, %selectedFont%

                GuiControl, 6:ChooseString, profileChoice, %selectedProfile%

                GuiControl, 6:, sandboxTimer, %sandboxTimer%
                GuiControl, 6:, showPausedTooltip, %showPausedTooltip%
                GuiControl, 6:, ShowUnpausedTooltip, %showUnpausedTooltip%
                GuiControl, 6:, PauseAfterPrint, %pauseAfterPrint%
                GuiControl, 6:, PauseOnUserInput, %pauseOnUserInput%
                GuiControl, 6:, doubleTapToPrint, %doubleTapToPrint%
                GuiControl, 6:, deleteAfterPrint, %deleteAfterPrint%
                GuiControl, 6:, blockPhysicalInput, %blockPhysicalInput%

                GuiControl, 6:, startPaused, %startPaused%
            }


            FormatSettingsIni()
            {
                global settingsFile

                FileRead, iniText, %settingsFile%
                iniText := RegExReplace(iniText, "\R+(?=\[)", "`r`n`r`n")

                FileDelete, %settingsFile%
                FileAppend, %iniText%, %settingsFile%
            }


            LoadProfileNames()
            {
                global settingsFile, profileName1, profileName2, profileName3

                IniRead, profileName1, %settingsFile%, Profile 1, ProfileName, Profile 1
                IniRead, profileName2, %settingsFile%, Profile 2, ProfileName, Profile 2
                IniRead, profileName3, %settingsFile%, Profile 3, ProfileName, Profile 3

                if (profileName1 = "" || StrLen(profileName1) > 20)
                    profileName1 := "Profile 1"

                if (profileName2 = "" || StrLen(profileName2) > 20)
                    profileName2 := "Profile 2"

                if (profileName3 = "" || StrLen(profileName3) > 20)
                    profileName3 := "Profile 3"
            }


            RefreshProfileNames()
            {
                global profileName1, profileName2, profileName3, selectedProfile

                profileList := profileName1 . "|" . profileName2 . "|" . profileName3

                GuiControl, 3:, profileChoice, |%profileList%

                if (selectedProfile = "Profile 1")
                    GuiControl, 3:Choose, profileChoice, 1
                else if (selectedProfile = "Profile 2")
                    GuiControl, 3:Choose, profileChoice, 2
                else if (selectedProfile = "Profile 3")
                    GuiControl, 3:Choose, profileChoice, 3

                GuiControl, 6:, profileChoice, |%profileList%

                if (selectedProfile = "Profile 1")
                    GuiControl, 6:Choose, profileChoice, 1
                else if (selectedProfile = "Profile 2")
                    GuiControl, 6:Choose, profileChoice, 2
                else if (selectedProfile = "Profile 3")
                    GuiControl, 6:Choose, profileChoice, 3
            }


            GetCurrentProfileName()
            {
                global selectedProfile, profileName1, profileName2, profileName3

                if (selectedProfile = "Profile 1")
                    return profileName1

                if (selectedProfile = "Profile 2")
                    return profileName2

                return profileName3
            }


            ProfileNameChanged:
                global selectedProfile, settingsFile, profileName1, profileName2, profileName3

                GuiControlGet, newName,, profileNameInput

                if (newName = "")
                    return

                if (StrLen(newName) > 20)
                    return

                newName := Trim(newName)

                if (newName = "")
                    return

                if ((selectedProfile != "Profile 1" && newName = profileName1)
                    || (selectedProfile != "Profile 2" && newName = profileName2)
                    || (selectedProfile != "Profile 3" && newName = profileName3))
                    return

                if (selectedProfile = "Profile 1")
                    profileName1 := newName
                else if (selectedProfile = "Profile 2")
                    profileName2 := newName
                else if (selectedProfile = "Profile 3")
                    profileName3 := newName

                IniWrite, %newName%, %settingsFile%, %selectedProfile%, ProfileName

                RefreshProfileNames()
            return

        ;/// Profiles Logic \\\

    ;//// Options \\\\


    ;\\\\ Printing & Management ////

        ;\\\ Printing Manager ///

            PrinterStateManager(source)
            {
                global keyInput, isPrintingCancelled, isPrinting, sendEnterAfterCancel, sandboxBind, sandboxPausedScript, pauseBind, drawMode, userInputMonitoring
                global quickOptions, quickOptionsGuiInitialized, doubleTapPendingKey

                if (source = "RShift" || source = "PauseKey" || source = "SandboxDown" || source = "Enter" || source = "PrintCancelled" || source = "UserInput")
                    ClearDoubleTapPending()

                if (source = "RShift" || source = "PauseKey")
                {

                    keyInput := !keyInput

                    if (!keyInput)
                    {
                        StopDrawingMode()
                        isPrintingCancelled := true
                        UpdatePrinterStatus("Paused")
                    }
                    else
                    {
                        isPrintingCancelled := false
                        UpdatePrinterStatus("Unpaused")
                    }

                    return
                }

                if (source = "SandboxDown")
                {
                    if (keyInput)
                    {
                        sandboxPausedScript := true
                        SetKeyInput(false)
                        StopDrawingMode()
                        isPrintingCancelled := true
                        UpdatePrinterStatus("Paused")
                    }

                    return
                }

                if (source = "SandboxUp")
                {
                    if (sandboxPausedScript && !keyInput)
                    {
                        sandboxPausedScript := false
                        SetKeyInput(true)
                        isPrintingCancelled := false
                        UpdatePrinterStatus("Unpaused")
                    }

                    return
                }

                if (source = "Enter")
                {
                    if (keyInput)
                    {
                        if (isPrinting)
                        {
                            sendEnterAfterCancel := true
                            isPrintingCancelled := true
                        }
                        else
                        {
                            Send, {Enter}
                        }

                        SetKeyInput(false)
                        StopDrawingMode()
                        UpdatePrinterStatus("Paused")
                    }
                    else
                    {
                        Send, {Enter}
                    }

                    return
                }

                if (source = "PrintCancelled")
                {
                    StopDrawingMode()
                    Send, {%sandboxBind% up}{j up}{w up}

                    if (sendEnterAfterCancel)
                    {
                        sendEnterAfterCancel := false
                        Send, {Enter}
                    }

                    userInputMonitoring := false
                    SetTimer, CheckUserInput, Off

                    userInputDetected := false

                    isPrinting := false

                    return
                }

                if (source = "ArrasFocus")
                {
                    if ((isPrinting || drawMode) && !WinActive("arras.io") && keyInput)
                    {
                        ClearDoubleTapPending()
                        SetKeyInput(false)
                        StopDrawingMode()
                        isPrintingCancelled := true
                        UpdatePrinterStatus("Paused")
                        return
                    }

                    if (quickOptions && !quickOptionsGuiInitialized)
                    {
                        CreateQuickOptionsGUI()
                        quickOptionsGuiInitialized := true

                        Gui, 6:Show, NoActivate
                    }

                    if (WinActive("arras.io") && quickOptions)
                        Gui, 6:Show, NoActivate
                    else
                        Gui, 6:Hide

                    if (keyInput)
                        UpdatePrinterStatus("Unpaused")
                    else
                        UpdatePrinterStatus("Paused")

                    return
                }

                if (source = "PrintFinished")
                {
                    if (keyInput)
                    {
                        SetKeyInput(false)
                        UpdatePrinterStatus("Paused")
                    }

                    return
                }

                if (source = "UserInput")
                {
                    SetKeyInput(false)
                    StopDrawingMode()
                    isPrintingCancelled := true
                    UpdatePrinterStatus("Paused")
                    return
                }
            }


            UpdatePrinterStatus(status)
            {
                global showPausedTooltip, showUnpausedTooltip

                if (!WinActive("arras.io"))
                {
                    Gui, 4:Hide
                    return
                }

                if (status = "Paused")
                {
                    if (showPausedTooltip)
                    {
                        GuiControl, 4:, PrinterStatusText, Script Paused
                        Gui, 4:Show, w140 h35 NoActivate
                    }
                    else
                    {
                        Gui, 4:Hide
                    }

                    return
                }

                if (status = "Unpaused")
                {
                    if (showUnpausedTooltip)
                    {
                        GuiControl, 4:, PrinterStatusText, Script Unpaused
                        Gui, 4:Show, w140 h35 NoActivate
                    }
                    else
                    {
                        Gui, 4:Hide
                    }

                    return
                }

                Gui, 4:Hide
            }


            SetKeyInput(state)
                {
                    global keyInput

                    if (state = "toggle")
                        keyInput := !keyInput
                    else
                        keyInput := state ? true : false
                }
            return


            CheckSandboxKey:
                keyIsHeld := IsBindHeld(sandboxBind)

                if (keyIsHeld && !sandboxWasHeld)
                {
                    sandboxWasHeld := true
                    PrinterStateManager("SandboxDown")
                }
                else if (!keyIsHeld && sandboxWasHeld)
                {
                    sandboxWasHeld := false
                    PrinterStateManager("SandboxUp")
                }
            return

        ;/// Printing Manager \\\


        ;\\\ Printer ///

            #If (keyInput && WinActive("arras.io"))

            PrintCharacter(points, character := "")
            {
                global keyInput, sandboxBind, isPrintingCancelled, isPrinting, printStartX, printStartY, orbCount, printSpeed, pauseAfterPrint, deleteAfterPrint
                global pauseOnUserInput, userInputDetected, userInputMonitoring, doubleTapToPrint, doubleTapPendingKey, printDelay

                if (doubleTapToPrint)
                {
                    currentKey := A_ThisHotkey

                    currentKey := RegExReplace(currentKey, "i)^[\$\*]+")
                    currentKey := RegExReplace(currentKey, "i)\s+up$")
                    StringLower, currentKey, currentKey

                    if (doubleTapPendingKey = currentKey)
                    {
                        ClearDoubleTapPending()
                    }
                    else
                    {
                        ClearDoubleTapPending()
                        doubleTapPendingKey := currentKey
                        SetTimer, DoubleTapTimeout, -5000
                        SetTimer, DoubleTapTooltip, 20
                        return
                    }
                }

                currentPrintSpeed := printSpeed

                slowCharacters := ["%", "Q", "§", "&", "@", "#"]

                if (printSpeed = 50)
                {
                    for index, slowCharacter in slowCharacters
                    {
                        if (character = slowCharacter)
                        {
                            currentPrintSpeed := 100
                            break
                        }
                    }
                }

                userInputDetected := false
                userInputMonitoring := false

                SetTimer, CheckUserInput, Off

                isPrinting := true
                Sleep, %printDelay%

                if (pauseOnUserInput)
                {
                    userInputMonitoring := true
                    SetTimer, CheckUserInput, 10
                }

                CoordMode, Mouse, Screen

                Send, {%sandboxBind% down}

                currentX := printStartX
                currentY := printStartY

                for index, point in points
                {
                    if (userInputDetected)
                    {
                        PrinterStateManager("UserInput")
                        PrinterStateManager("PrintCancelled")
                        return
                    }

                    if (isPrintingCancelled)
                    {
                        PrinterStateManager("PrintCancelled")
                        return
                    }

                    if (index = 1)
                    {
                        currentX := printStartX + point[1]
                        currentY := printStartY + point[2]
                    }
                    else
                    {
                        currentX := currentX + point[1]
                        currentY := currentY + point[2]
                    }

                    MouseMove, % currentX, % currentY

                    Sleep, %currentPrintSpeed%

                    Loop, %orbCount%
                        Send, ch
                }

                currentX := printStartX
                currentY := printStartY

                for index, point in points
                {
                    if (userInputDetected)
                    {
                        PrinterStateManager("UserInput")
                        PrinterStateManager("PrintCancelled")
                        return
                    }

                    if (isPrintingCancelled)
                    {
                        PrinterStateManager("PrintCancelled")
                        return
                    }

                    if (index = 1)
                    {
                        currentX := printStartX + point[1]
                        currentY := printStartY + point[2]
                    }
                    else
                    {
                        currentX := currentX + point[1]
                        currentY := currentY + point[2]
                    }

                    MouseMove, % currentX, % currentY

                    Sleep, %currentPrintSpeed%

                    if (index = 1)
                        Send, {j down}
                    else if (index = points.MaxIndex())
                    {
                        Send, {j up}

                        if (!deleteAfterPrint)
                            Send, {%sandboxBind% up}
                    }
                    else
                        Send, {j up}{j down}
                }

                Send, {j up}

                if (deleteAfterPrint && orbCount > 1)
                {
                    if (userInputDetected)
                    {
                        PrinterStateManager("UserInput")
                        PrinterStateManager("PrintCancelled")
                        return
                    }

                    if (isPrintingCancelled)
                    {
                        PrinterStateManager("PrintCancelled")
                        return
                    }

                    Send, {w down}
                    MouseMove, % currentX + 250, % currentY
                    Sleep, 100
                    Send, {w up}

                    MouseMove, %currentX%, %currentY%
                    Sleep, 100

                    Loop, % points.MaxIndex()
                    {
                        if (userInputDetected)
                        {
                            PrinterStateManager("UserInput")
                            PrinterStateManager("PrintCancelled")
                            return
                        }

                        if (isPrintingCancelled)
                        {
                            PrinterStateManager("PrintCancelled")
                            return
                        }

                        index := points.MaxIndex() - A_Index + 1

                        MouseMove, %currentX%, %currentY%
                        Sleep, %currentPrintSpeed%

                        currentX -= points[index][1]
                        currentY -= points[index][2]

                        Send, k
                    }
                }

                Send, {%sandboxBind% up}{j up}{w up}

                if (pauseAfterPrint)
                    PrinterStateManager("PrintFinished")

                userInputMonitoring := false
                SetTimer, CheckUserInput, Off

                isPrinting := false
            }

            #If

        ;/// Printer \\\


        ;\\\ Double-Tap Logic ///

            DoubleTapTimeout:
                ClearDoubleTapPending()
            return

            DoubleTapTooltip:
                if (doubleTapPendingKey = "")
                {
                    SetTimer, DoubleTapTooltip, Off
                    ToolTip,,,, 2
                    return
                }

                CoordMode, Mouse, Screen
                MouseGetPos, tooltipX, tooltipY
                StringUpper, tooltipKey, doubleTapPendingKey
                tooltipText := tooltipKey . " selected"
                ToolTip, %tooltipText%, % tooltipX + 18, % tooltipY + 18, 2
            return

            ClearDoubleTapPending()
            {
                global doubleTapPendingKey

                SetTimer, DoubleTapTimeout, Off
                SetTimer, DoubleTapTooltip, Off

                doubleTapPendingKey := ""
                ToolTip,,,, 2
            }

        ;/// Double-Tap Logic \\\


        ;\\\ Pause on Input Detection Logic ///

            CheckUserInput:
                if (!pauseOnUserInput || !userInputMonitoring || !isPrinting || userInputDetected)
                    return

                if (!WinActive("arras.io"))
                    return

                Loop, 255
                {
                    vk := A_Index

                    if (vk >= 0x30 && vk <= 0x39)
                        keyName := Format("vk{:02X}", vk)

                    else if (vk >= 0x41 && vk <= 0x5A)
                        keyName := Format("vk{:02X}", vk)

                    else if (vk >= 0x60 && vk <= 0x69)
                        keyName := Format("vk{:02X}", vk)

                    else if (vk >= 0x70 && vk <= 0x87)
                        keyName := Format("vk{:02X}", vk)

                    else if (vk = 0x08 || vk = 0x09 || vk = 0x0D
                        || vk = 0x10 || vk = 0x11 || vk = 0x12
                        || vk = 0x13 || vk = 0x14 || vk = 0x1B
                        || vk = 0x20 || vk = 0x21 || vk = 0x22
                        || vk = 0x23 || vk = 0x24 || vk = 0x25
                        || vk = 0x26 || vk = 0x27 || vk = 0x28
                        || vk = 0x2C || vk = 0x2D || vk = 0x2E
                        || vk = 0x5B || vk = 0x5C || vk = 0x5D
                        || vk = 0xA0 || vk = 0xA1 || vk = 0xA2
                        || vk = 0xA3 || vk = 0xA4 || vk = 0xA5)
                        keyName := Format("vk{:02X}", vk)

                    else
                        continue

                    if (GetKeyState(keyName, "P"))
                    {
                        userInputDetected := true
                        return
                    }
                }

                if (GetKeyState("LButton", "P")
                    || GetKeyState("RButton", "P")
                    || GetKeyState("MButton", "P")
                    || GetKeyState("XButton1", "P")
                    || GetKeyState("XButton2", "P"))
                {
                    userInputDetected := true
                }
            return

        ;/// Pause on Input Detection Logic \\\


        ;\\\ Drawing Mode ///

            StopDrawingMode()
            {
                global drawMode
                drawMode := false
                SetTimer, DrawingTool, Off
            }

            DrawingTool:
                if (!drawMode)
                    return

                MouseGetPos, currX, currY

                if (currX != prevX || currY != prevY) {
                    send, {%sandboxBind% down}
                    Loop, %orbCount%
                        {
                            Send, ch
                        }
                    send, {%sandboxBind% up}
                }

                prevX := currX
                prevY := currY
            return

            #IfWinActive arras.io

            DrawingModeHotkey:
                if (!keyInput)
                    return
                drawMode := !drawMode
                if (drawMode) {
                    MouseGetPos, prevX, prevY
                    SetTimer, DrawingTool, %drawModeSpeed%
                } else {
                    SetTimer, DrawingTool, Off
                }
            return

        ;/// Drawing Mode \\\

    ;//// Printing & Management \\\\


    ;\\\\ Hotkeys ////

        ;\\\ Printing Keys ///

            SetPrintPosition:
                MouseGetPos, printStartX, printStartY
                SaveSettings()
                ToolTip, % "Printing position saved: " printStartX ", " printStartY
                SetTimer, RemovePrintPositionTooltip, -1500
            return

            RemovePrintPositionTooltip:
            ToolTip
            return


            PrinterPauseHotkey:
            PrinterStateManager("PauseKey")
            return


            CheckArrasFocus:
            PrinterStateManager("ArrasFocus")
            return


            $*RShift::
            PrinterStateManager("RShift")
            return


            $*Enter::
            PrinterStateManager("Enter")
            return

            #IfWinActive

        ;/// Printing Keys \\\

        ;\\\ Menu Keys ///

            $*ESC::
            if GetKeyState("Shift", "P")
            {
                ExitApp
            }
            else
            {
                MsgBox, 4, Confirm Close, Are you sure you want to exit the script?
                IfMsgBox, Yes
                    ExitApp
            }
            return

            $*F1::
            CreateMainMenuGUI()
            return


            $*F2::
            Gosub, ShowOptions
            return
        
        ;/// Menu Keys \\\

        ;\\\ Input Blocking ///

            ShouldBlockPhysicalKey(key)
            {
                global blockPhysicalInput, isPrinting, pauseBind, drawBind, positionBind, sandboxBind

                if (!blockPhysicalInput || !isPrinting || !WinActive("arras.io"))
                    return false

                if (key = pauseBind || key = drawBind || key = positionBind || key = sandboxBind)
                    return false

                return true
            }

            RegisterPhysicalBlockHotkeys()
            {
                blockedKeys := ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
                blockHandler := Func("BlockPhysicalKey")

                for index, key in blockedKeys
                {
                    blockCondition := Func("ShouldBlockPhysicalKey").Bind(key)

                    Hotkey, If, % blockCondition
                    Hotkey, % "$*" key, % blockHandler, On
                    Hotkey, % "$*" key " up", % blockHandler, On
                }

                Hotkey, If
            }

            BlockPhysicalKey()
            {
                return
            }

        ;/// Input Blocking \\\

    ;//// Hotkeys \\\\

;///// Functions \\\\\



;\\\\\ Prints /////

    #If (keyInput && WinActive("arras.io") && !isPrinting)

    ;\\\\ Prints A-Z ////

        $A up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-15, 40])
                points.Push([-15, 40])
                points.Push([-15, 40])
                points.Push([-15, 40])
                points.Push([45, -50])
                points.Push([30, 0])
                points.Push([0, -70])
                points.Push([15, 40])
                points.Push([15, 40])
                points.Push([15, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -160])
                points.Push([0, 80])
                points.Push([40, -80])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }

            PrintCharacter(points)
        return

        $B up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([25, 25])
                points.Push([0, 30])
                points.Push([-65, -15])
                points.Push([40, 40])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([72, -15])
                points.Push([0, 30])
                points.Push([-32, 25])
                points.Push([-40, 0])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([40, 0])
                points.Push([40, 40])
                points.Push([-40, 40])
                points.Push([40, 40])
                points.Push([-40, 40])
                points.Push([-40, 0])
            }
            PrintCharacter(points)
        return

        $C up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-40, 0])
                points.Push([-28, 12])
                points.Push([-12, 28])
                points.Push([-5, 40])
                points.Push([5, 40])
                points.Push([12, 28])
                points.Push([28, 12])
                points.Push([40, 0])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }
            PrintCharacter(points)
        return

        $D up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([40, 0])
                points.Push([23, 17])
                points.Push([12, 28])
                points.Push([4, 35])
                points.Push([-4, 35])
                points.Push([-12, 28])
                points.Push([-23, 17])
                points.Push([-40, 0])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([40, 0])
                points.Push([40, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-40, 40])
                points.Push([-40, 0])
            }
            PrintCharacter(points)
        return

        $E up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([120, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([-40, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([120, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([-40, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }
            PrintCharacter(points)
        return

        $F up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([120, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([-40, 40])
                points.Push([0, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([120, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([-40, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $G up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-40, 0])
                points.Push([-28, 12])
                points.Push([-12, 28])
                points.Push([-5, 40])
                points.Push([5, 40])
                points.Push([12, 28])
                points.Push([28, 12])
                points.Push([40, 0])
                points.Push([0, -40])
                points.Push([0, -40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, -40])
                points.Push([0, -40])
            }
            PrintCharacter(points)
        return

        $H up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -80])
                points.Push([40, -80])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -80])
                points.Push([40, -80])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $I up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([-40, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-40, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }
            PrintCharacter(points)
        return

        $J up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-14, 26])
                points.Push([-26, 14])
                points.Push([-30, -10])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-30, 30])
                points.Push([-40, 0])
            }
            PrintCharacter(points)
        return

        $K up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([80, 0])
                points.Push([-20, -40])
                points.Push([-20, -40])
                points.Push([20, -40])
                points.Push([20, -40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([80, -160])
                points.Push([0, 40])
                points.Push([-40, 40])
                points.Push([40, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $L up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }
            PrintCharacter(points)
        return

        $M up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 160])
                points.Push([6, -40])
                points.Push([6, -40])
                points.Push([6, -40])
                points.Push([6, -40])
                points.Push([15, 38])
                points.Push([15, 38])
                points.Push([15, 38])
                points.Push([15, -38])
                points.Push([15, -38])
                points.Push([15, -38])
                points.Push([6, 40])
                points.Push([6, 40])
                points.Push([6, 40])
                points.Push([6, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 160])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([20, 20])
                points.Push([20, 20])
                points.Push([20, 20])
                points.Push([20, -20])
                points.Push([20, -20])
                points.Push([20, -20])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }

            PrintCharacter(points)
        return

        $N up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 160])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([22, 32])
                points.Push([22, 32])
                points.Push([22, 32])
                points.Push([22, 32])
                points.Push([22, 32])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 160])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([22, 32])
                points.Push([22, 32])
                points.Push([22, 32])
                points.Push([22, 32])
                points.Push([22, 32])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
            }

            PrintCharacter(points)
        return

        $O up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-24, -14])
                points.Push([-12, -26])
                points.Push([-5, -32])
                points.Push([5, -32])
                points.Push([12, -26])
                points.Push([24, -14])
                points.Push([30, -8])
                points.Push([28, 8])
                points.Push([24, 14])
                points.Push([12, 26])
                points.Push([5, 32])
                points.Push([-5, 32])
                points.Push([-12, 26])
                points.Push([-24, 14])
                points.Push([-30, 8])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -160])
                points.Push([0, 160])
                points.Push([40, -160])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $P up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([30, -20])
                points.Push([0, -40])
                points.Push([-30, -20])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([35, -40])
                points.Push([-35, -40])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $Q up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-24, -14])
                points.Push([-12, -26])
                points.Push([-5, -32])
                points.Push([5, -32])
                points.Push([12, -26])
                points.Push([24, -14])
                points.Push([30, -8])
                points.Push([28, 8])
                points.Push([24, 14])
                points.Push([12, 26])
                points.Push([5, 32])
                points.Push([-5, 32])
                points.Push([-12, 26])
                points.Push([-24, 14])
                points.Push([-30, 8])
                points.Push([0, 25])
                points.Push([10, 20])
                points.Push([18, 10])
                points.Push([20, 2])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -160])
                points.Push([0, 160])
                points.Push([40, -160])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-14, 27])
                points.Push([-10.5, -31])
                points.Push([21, 62])
            }
            PrintCharacter(points, "Q")
        return

        $R up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -160])
                points.Push([0, 80])
                points.Push([26, 40])
                points.Push([5, -99])
                points.Push([0, 42])
                points.Push([9, 97])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -160])
                points.Push([0, 80])
                points.Push([40, -40])
                points.Push([0, 80])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $S up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-35, -5])
                points.Push([-30, 10])
                points.Push([-10, 30])
                points.Push([10, 30])
                points.Push([30, 10])
                points.Push([30, 10])
                points.Push([10, 30])
                points.Push([-10, 30])
                points.Push([-30, 10])
                points.Push([-35, -5])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-40, 0])
                points.Push([-40, 0])
            }
            
            PrintCharacter(points)
        return

        $T up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([-40, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([-40, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $U up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([12, 27])
                points.Push([32, 13])
                points.Push([32, -13])
                points.Push([12, -27])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
            }
            PrintCharacter(points)
        return

        $V up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([14, 40])
                points.Push([14, 40])
                points.Push([14, 40])
                points.Push([70, -120])
                points.Push([-14, 40])
                points.Push([-14, 40])
                points.Push([-14, 40])
                points.Push([-14, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([30, 40])
                points.Push([0, 40])
                points.Push([30, 40])
                points.Push([30, -40])
                points.Push([0, -40])
                points.Push([30, -40])
                points.Push([0, -40])
            }
            PrintCharacter(points)
        return

        $W up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([6, 40])
                points.Push([6, 40])
                points.Push([6, 40])
                points.Push([6, 40])
                points.Push([15, -38])
                points.Push([15, -38])
                points.Push([15, -38])
                points.Push([15, 38])
                points.Push([15, 38])
                points.Push([15, 38])
                points.Push([6, -40])
                points.Push([6, -40])
                points.Push([6, -40])
                points.Push([6, -40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([20, -20])
                points.Push([20, -20])
                points.Push([20, -20])
                points.Push([20, 20])
                points.Push([20, 20])
                points.Push([20, 20])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
            }
            PrintCharacter(points)
        return

        $X up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([23, 40])
                points.Push([23, 40])
                points.Push([23, 40])
                points.Push([23, 40])
                points.Push([0, -160])
                points.Push([-23, 40])
                points.Push([-46, 80])
                points.Push([-23, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([40, 40])
                points.Push([-40, 40])
                points.Push([0, 40])
                points.Push([80, -160])
                points.Push([0, 40])
                points.Push([0, 80])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $Y up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([24, 40])
                points.Push([26, 40])
                points.Push([50, -80])
                points.Push([-24, 40])
                points.Push([-26, 80])
                points.Push([0, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([80, -40])
                points.Push([0, 40])
                points.Push([-40, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $Z up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([-20, 40])
                points.Push([-20, 40])
                points.Push([-20, 40])
                points.Push([-20, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, 40])
                points.Push([-40, 40])
                points.Push([-40, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }
            PrintCharacter(points)
        return

    ;//// Prints A-Z \\\\


    ;\\\\ Prints 0-9 ////

        $0 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([12, 147])
                points.Push([-12, -27])
                points.Push([-3, -40])
                points.Push([3, -40])
                points.Push([12, -27])
                points.Push([32, -13])
                points.Push([32, 13])
                points.Push([12, 27])
                points.Push([3, 40])
                points.Push([-3, 40])
                points.Push([-12, 27])
                points.Push([-32, 13])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -160])
                points.Push([0, 160])
                points.Push([40, -160])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $1 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-26, 28])
                points.Push([-25, 27])
                points.Push([51, -15])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, -40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-40, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }
            PrintCharacter(points)
        return

        $2 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([35, -20])
                points.Push([35, 20])
                points.Push([0, 40])
                points.Push([-20, 35])
                points.Push([-24, 32])
                points.Push([-26, 32])
                points.Push([40, 0])
                points.Push([40, 0])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
            }
            PrintCharacter(points)
        return

        $3 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([35, -20])
                points.Push([35, 20])
                points.Push([5, 25])
                points.Push([-15, 35])
                points.Push([-40, 0])
                points.Push([55, 35])
                points.Push([-5, 25])
                points.Push([-35, 20])
                points.Push([-35, -20])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([80, 40])
                points.Push([0, 40])
                points.Push([-40, 0])
                points.Push([-40, 0])
            }
            PrintCharacter(points)
        return

        $4 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([-28, 32])
                points.Push([-25, 33])
                points.Push([-20, 35])
                points.Push([40, 0])
                points.Push([68, 0])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, -80])
                points.Push([0, 40])
                points.Push([0, 80])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $5 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([25, 10])
                points.Push([15, 30])
                points.Push([-15, 30])
                points.Push([-25, 10])
                points.Push([-40, -2])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, 0])
                points.Push([40, 40])
                points.Push([-40, 40])
                points.Push([-40, 0])
            }

            PrintCharacter(points)
        return

        $6 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([30, 10])
                points.Push([10, 30])
                points.Push([-10, 30])
                points.Push([-30, 10])
                points.Push([-30, -10])
                points.Push([-10, -30])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([12, -28])
                points.Push([28, -12])
                points.Push([30, -3])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-40, 0])
                points.Push([-40, 0])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([40, 0])
                points.Push([40, 0])
            }

            PrintCharacter(points)
        return

        $7 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([-15, 40])
                points.Push([-15, 40])
                points.Push([-15, 40])
                points.Push([-15, 40])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $8 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-13, -33])
                points.Push([13, -33])
                points.Push([33, -13])
                points.Push([32, -13])
                points.Push([12, -27])
                points.Push([-12, -27])
                points.Push([-32, -13])
                points.Push([-32, 13])
                points.Push([-12, 27])
                points.Push([12, 27])
                points.Push([65, 26])
                points.Push([13, 33])
                points.Push([-13, 33])
                points.Push([-33, 13])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([40, -160])
                points.Push([0, 80])
                points.Push([0, 80])
                points.Push([40, -160])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
            }
            PrintCharacter(points)
        return

        $9 up::
            if (selectedFont = "Default Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-30, -10])
                points.Push([-10, -30])
                points.Push([10, -30])
                points.Push([30, -10])
                points.Push([30, 10])
                points.Push([10, 30])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-12, 28])
                points.Push([-28, 12])
                points.Push([-30, 3])
            }

            if (selectedFont = "Legacy Font")
            {
                points := []
                points.Push([0, 0])
                points.Push([-40, 0])
                points.Push([0, -40])
                points.Push([0, -40])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([-40, 0])
                points.Push([-40, 0])
            }
            PrintCharacter(points)
        return

    ;//// Prints 0-9 \\\\


    ;\\\\ Special Characters ////

        ;\\\ +Shift ///

            $*° up::
                points := []
                points.Push([0, 0])
                points.Push([0, -20])
                points.Push([-23, -13])
                points.Push([-23, 13])
                points.Push([0, 20])
                points.Push([23, 13])
                PrintCharacter(points)
            return

            $*! up::
                points := []
                points.Push([0, 0])
                points.Push([0, 40])
                points.Push([0, 40])
                points.Push([0, 80])
                PrintCharacter(points)
            return

            $*" up::
                points := []
                points.Push([0, 0])
                points.Push([0, 20])
                points.Push([50, -20])
                points.Push([0, 20])
                PrintCharacter(points)
            return

            $*§ up::
                points := []
                points.Push([0, 0])
                points.Push([-35, -5])
                points.Push([-30, 10])
                points.Push([-10, 30])
                points.Push([10, 30])
                points.Push([30, 10])
                points.Push([30, 10])
                points.Push([10, 30])
                points.Push([-10, 30])

                points.Push([-65, -55])
                points.Push([-10, 30])
                points.Push([10, 30])
                points.Push([30, 10])
                points.Push([30, 10])
                points.Push([10, 30])
                points.Push([-10, 30])
                points.Push([-30, 10])
                points.Push([-35, -5])
                PrintCharacter(points, "§")
            return

            $*$ up::
                points := []
                points.Push([0, 0])
                points.Push([-35, -25])
                points.Push([0, 20])
                points.Push([-30, 10])
                points.Push([-10, 30])
                points.Push([10, 30])
                points.Push([30, 10])
                points.Push([30, 10])
                points.Push([10, 30])
                points.Push([-10, 30])
                points.Push([-30, 10])
                points.Push([-35, -5])
                points.Push([35, 25])
                PrintCharacter(points)
            return

            $*% up::
                points := []
                points.Push([0, 0])
                points.Push([0, 20])
                points.Push([23, 13])
                points.Push([23, -13])
                points.Push([0, -20])
                points.Push([-23, -13])

                points.Push([100, 110])
                points.Push([0, 20])
                points.Push([23, 13])
                points.Push([23, -13])
                points.Push([0, -20])
                points.Push([-23, -13])

                points.Push([-96, 55])
                points.Push([17, -40])
                points.Push([17, -40])
                points.Push([17, -40])
                points.Push([17, -40])
                PrintCharacter(points, "%")
            return

            $*& up::
                points := []
                points.Push([0, 0])
                points.Push([-23, -27])
                points.Push([-23, -27])
                points.Push([-23, -27])
                points.Push([-23, -27])
                points.Push([-23, -18])
                points.Push([-13, -26])
                points.Push([13, -26])
                points.Push([25, -8])
                points.Push([25, 8])
                points.Push([13, 26])
                points.Push([-13, 26])

                points.Push([-48, 48])
                points.Push([-20, 23])
                points.Push([-8, 31])
                points.Push([17, 23])
                points.Push([32, 5])
                points.Push([30, -15])
                points.Push([45, -58])
                PrintCharacter(points, "&")
            return

            $*/ up::
                points := []
                points.Push([0, 175])
                points.Push([15, -37])
                points.Push([15, -37])
                points.Push([15, -37])
                points.Push([15, -37])
                points.Push([15, -37])
                PrintCharacter(points)
            return

            $*( up::
                points := []
                points.Push([0, 0])
                points.Push([-12, 28])
                points.Push([-4, 35])
                points.Push([4, 35])
                points.Push([12, 28])
                PrintCharacter(points)
            return

            $*) up::
                points := []
                points.Push([0, 0])
                points.Push([12, 28])
                points.Push([4, 35])
                points.Push([-4, 35])
                points.Push([-12, 28])
                PrintCharacter(points)
            return

            $*= up::
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])

                points.Push([-80, 60])
                points.Push([40, 0])
                points.Push([40, 0])
                PrintCharacter(points)
            return

            $*? up::
                if (selectedFont = "Default Font")
                {
                    points := []
                    points.Push([0, 0])
                    points.Push([35, -20])
                    points.Push([35, 20])
                    points.Push([0, 40])
                    points.Push([-35, 20])
                    points.Push([0, 80])
                }

                if (selectedFont = "Legacy Font")
                {
                    points := []
                    points.Push([0, 0])
                    points.Push([40, 0])
                    points.Push([40, 0])
                    points.Push([0, 40])
                    points.Push([-40, 40])
                    points.Push([0, 80])
                }
                PrintCharacter(points)
            return

            $*' up::
                points := []
                points.Push([0, 0])
                points.Push([0, 20])
                PrintCharacter(points)
            return

            $*> up::
                points := []
                points.Push([0, 0])
                points.Push([35, 22])
                points.Push([35, 22])
                points.Push([-35, 22])
                points.Push([-35, 22])
                PrintCharacter(points)
            return

            $*; up::
                points := []
                points.Push([0, 0])
                points.Push([0, 80])
                points.Push([-3, 22])
                points.Push([-9, 18])
                PrintCharacter(points)
            return

            $*: up::
                points := []
                points.Push([0, 0])
                points.Push([0, 80])
                PrintCharacter(points)
            return

            $*_ up::
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                PrintCharacter(points)
            return

        ;/// +Shift \\\


        ;\\\ +RAlt - Alt Gr ///

            $*{ up::
                points := []
                points.Push([0, 0])
                points.Push([-15, 10])
                points.Push([-3, 30])
                points.Push([-18, 30])
                points.Push([18, 30])
                points.Push([3, 30])
                points.Push([15, 10])
                PrintCharacter(points)
            return

            $*[ up::
                points := []
                points.Push([0, 0])
                points.Push([-23, 0])
                points.Push([0, 33])
                points.Push([0, 33])
                points.Push([0, 33])
                points.Push([0, 33])
                points.Push([23, 0])
                PrintCharacter(points)
            return

            $*] up::
                points := []
                points.Push([0, 0])
                points.Push([23, 0])
                points.Push([0, 33])
                points.Push([0, 33])
                points.Push([0, 33])
                points.Push([0, 33])
                points.Push([-23, 0])
                PrintCharacter(points)
            return

            $*} up::
                points := []
                points.Push([0, 0])
                points.Push([15, 10])
                points.Push([3, 30])
                points.Push([18, 30])
                points.Push([-18, 30])
                points.Push([-3, 30])
                points.Push([-15, 10])
                PrintCharacter(points)
            return

            $*\ up::
                points := []
                points.Push([0, 175])
                points.Push([-15, -37])
                points.Push([-15, -37])
                points.Push([-15, -37])
                points.Push([-15, -37])
                points.Push([-15, -37])
                PrintCharacter(points)
            return

            $*@ up::
                points := []

                points.Push([0, 0])
                points.Push([-36, -9])
                points.Push([-30, -20])
                points.Push([-20, -30])
                points.Push([-9, -36])
                points.Push([9, -36])
                points.Push([20, -30])
                points.Push([30, -20])
                points.Push([36, -9])
                points.Push([36, 9])
                points.Push([30, 20])
                points.Push([20, 30])
                points.Push([9, 36])
                points.Push([-11, 34])
                points.Push([-28, 12])

                points.Push([-27, -6])
                points.Push([-37.5, 1])
                points.Push([-20, -23])
                points.Push([-1, -33.5])
                points.Push([21, -18])
                points.Push([36, 1])
                points.Push([3, 34])

                PrintCharacter(points, "@")
            return

            $*€ up::
                points := []

                points.Push([0, 0])
                points.Push([-35, -15])
                points.Push([-33, 17])
                points.Push([-17, 33])

                points.Push([-25, 15])
                points.Push([50, 0])
                points.Push([25, 0])

                points.Push([-55, 25])

                points.Push([-20, 25])
                points.Push([50, 0])
                points.Push([25, 0])

                points.Push([-50, 15])
                points.Push([17, 33])
                points.Push([33, 17])
                points.Push([35, -15])

                PrintCharacter(points)
            return

            $*~ up::
                points := []

                points.Push([0, 0])
                points.Push([10, -12])
                points.Push([14, -8])
                points.Push([12, 0])
                points.Push([12, 10])
                points.Push([14, 10])
                points.Push([12, 0])
                points.Push([14, -8])
                points.Push([12, -12])

                PrintCharacter(points)
            return

            $*| up::
                points := []
                points.Push([0, 0])
                points.Push([0, 37])
                points.Push([0, 37])
                points.Push([0, 37])
                points.Push([0, 37])
                points.Push([0, 37])
                PrintCharacter(points)
            return

        ;/// +RAlt - Alt Gr \\\


        ;\\\ No Modifiers ///

            $*^ up::
                points := []
                points.Push([0, 70])
                points.Push([22, -35])
                points.Push([22, -35])
                points.Push([22, 35])
                points.Push([22, 35])
                PrintCharacter(points)
            return

            $*+ up::
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                points.Push([-40, -40])
                points.Push([0, 80])
                PrintCharacter(points)
            return

            $*# up::
                points := []
                points.Push([0, 0])
                points.Push([-7, 40])
                points.Push([-7, 40])
                points.Push([-7, 40])
                points.Push([-7, 40])

                points.Push([80, 0])
                points.Push([7, -40])
                points.Push([7, -40])
                points.Push([7, -40])
                points.Push([7, -40])

                points.Push([23, 40])
                points.Push([-70, 0])
                points.Push([-70, 0])

                points.Push([-14, 80])
                points.Push([70, 0])
                points.Push([70, 0])
                PrintCharacter(points, "#")
            return

            $*< up::
                points := []
                points.Push([0, 0])
                points.Push([-35, 22])
                points.Push([-35, 22])
                points.Push([35, 22])
                points.Push([35, 22])
                PrintCharacter(points)
            return

            $*, up::
                points := []
                points.Push([0, 0])
                points.Push([-3, 22])
                points.Push([-9, 18])
                PrintCharacter(points)
            return

            $*. up::
                if (!keyInput)
                    return

                Send,{%sandboxBind% down}{c}{h}{%sandboxBind% up}
            return

            $*- up::
                points := []
                points.Push([0, 0])
                points.Push([40, 0])
                points.Push([40, 0])
                PrintCharacter(points)
            return

        ;/// No Modifiers \\\

    ;//// Special Characters \\\\

    #If

;///// Prints \\\\\