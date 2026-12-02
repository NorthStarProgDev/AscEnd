#include-once

#cs ----------------------------------------------------------------------------

    AutoIt Version: 3.3.18.5
    Author:         Coax
	Edited by NorthStar 10/30/26

    Script Function:
    Farmer Hamnet - Pre Searing

#ce ----------------------------------------------------------------------------

Global $HamnetPath[4][2] = [ _
    [1633, 6537], _
    [2309, 5478], _
    [2505, 4617],  _
	[2419, 5074]  _
    ]

Global $HamnetBandits[4] = [8675, 8676, 2574, 5885]

Global $HamnetLeavePath[2][2] = [ _
    [-176, 8762], _
    [357, 7858] _
    ]


Global $currLevel = 0
Global $oldLevel = 0
Global $HamnetState

Func Farm_Hamnet()
    While 1
        If CountSlots() < $invCheck Then InventoryPre()
        If Not $hasBonus Then GetBonus()

        HamnetSetup()

        While CountSlotS() >= $minRegSlots
            If Not $BotRunning Then
                ResetStart()
                Return
            EndIf

            Hamnet()
        WEnd
    WEnd
EndFunc

Func HamnetSetup()
    If Map_GetMapID() = 165 Then
        LogInfo("We are in Foible's Fair. Starting the bandit farm...")
    ElseIf Map_GetMapID() <> 165 And Map_IsMapUnlocked(165) Then
        LogInfo("We are not in Foible's Fair. Teleporting to Foible's Fair...")
        RndTravel(165)
        Sleep(2000)
    ElseIf Not Map_IsMapUnlocked(165) Then
        LogWarn("Foible's Fair is not unlocked on this character, lets try to run there...")
        While Not UnlockFoibles()
            LogError("Failed to unlock Foible's Fair. Retrying...")
            Sleep(2000)
        WEnd
    EndIf

    QuestActive(0x4A1)
    Sleep(750)
    $HamnetState = Quest_GetQuestInfo(0x4A1, "LogState")

    If $HamnetState = 1 Then
        LogInfo("Lets kill some Banditos!")
    ElseIf $HamnetState = 0 Then
        LogInfo("We don't have the Hamnet quest!")
        LogWarn("Check to see when it's next available.")
        LogStatus("Bot will now pause...")
        $BotRunning = False
        Return
    ElseIf $HamnetState = 3 Then
        LogInfo("Hamnet quest is completed!")
        LogError("Cannot proceed with the farm.")
        LogStatus("Bot will now pause...")
        $BotRunning = False
        Return
    EndIf

    Sleep(1000)
EndFunc

Func Hamnet()
    If Map_GetMapID() <> 165 Then
        RndTravel(165)
    EndIf

    $currLevel = Agent_GetAgentInfo(-2, "Level")

    If $_19Stop And $currLevel >= 19 Then
        LogWarn("Reached level 19, stopping the farm.")
        LogStatus("Bot will now pause.")
        $BotRunning = False
        Return
    EndIf

    If $currLevel > $oldLevel Then
        LogWarn("You are now level " & $currLevel & "!")
        Sleep(750)
        $oldLevel = $currLevel
    EndIf

    ExitFoibles()

    $RunTime = TimerInit()

    MoveTo(709, 7115)
    LogInfo("Got imps? ")
    UseSummoningStone()
    Cache_SkillBar()

    Sleep(250)
    RunTo($HamnetPath)

    AggroMoveSmartFilter(2574, 5885, 2200, 2200, 0, False)

    If SurvivorMode() Or GetPartyDead() Then
        LogError("Run failed. Restarting...")
        UpdateStats()
        Return
    EndIf

    LogInfo("Run complete. Restarting...")
    UpdateStats()
    Sleep(250)
EndFunc
