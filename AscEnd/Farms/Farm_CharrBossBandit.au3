#include-once

#cs ----------------------------------------------------------------------------

    AutoIt Version: 3.3.18.0
    Author:         NorthStar

    Script Function:
    Charr Boss Farm From Piken Square - Pre Searing

    Outpost is Pre-Searing Piken Square (779). The recorded route zones into map 147.

#ce ----------------------------------------------------------------------------

Global Const $MAP_ID_PIKEN = 779
Global Const $MAP_ID_PIKEN_ZONE = 147

; Staging point inside the square. The gate itself is not on this path:
; walking onto [-10252, 4417] zones out, and a second move to it walks back in.
Global $PikenExitPath[1][2] = [ _
    [-12131, 2971] _
    ]

Func Farm_CharrBossPiken()
    Local $CharrCarvings[1][2] = [[423, "Charr Carvings"]]

    $CharrBossFarm = True ; Set this to 'True' if you only want to farm charr bosses, if 'False' will pickup all collectibles.
    If Not PikenSetup() Then
        ResetStart()
        Return
    EndIf

    While 1
        If CountSlots() < $invCheck Then InventoryPre()
        If Not $BotRunning Then
            ResetStart()
            Return
        EndIf

        If Not $hasBonus Then GetBonus()

        While CountSlots() >= $minCharrSlots
            If Not $BotRunning Then
                If Not $NickRun And Not $TwoFiddy Then
                    ResetStart()
                EndIf
                Return
            EndIf

            ; Dead in the zone is still map 147, so a map-id check alone never travels home.
            If GetPartyDead() Or (Map_GetMapID() <> $MAP_ID_PIKEN And Map_GetMapID() <> $MAP_ID_PIKEN_ZONE) Then
                If Not ReturnToPiken() Then
                    LogError("Failed to return to Piken Square.")
                    Sleep(2000)
                    ContinueLoop
                EndIf
            EndIf

            While CountSlots() >= $minCharrSlots
                If $NickRun Or $TwoFiddy Then
                    Local $currentCount = GetItemCountByModelID($CharrCarvings[0][0])
                    Local $targetCount, $msg

                    If $NickRun Then
                        $targetCount = 25
                        $msg = "Nicholas farm goal reached! "
                    ElseIf $TwoFiddy Then
                        $targetCount = 250
                        $msg = "You got that mad stack brother! "
                    EndIf

                    If $currentCount >= $targetCount Then
                        LogInfo($msg & "Collected " & $currentCount & " " & $CharrCarvings[0][1])
                        Return
                    EndIf
                EndIf

                If Not CharrCombatPiken() Then ExitLoop
            WEnd
        WEnd
    WEnd
EndFunc

Func LeavePiken()
    If Map_GetMapID() = $MAP_ID_PIKEN_ZONE Then Return True

    If Map_GetMapID() <> $MAP_ID_PIKEN Then
        RndTravel($MAP_ID_PIKEN)
        Sleep(1000)
    EndIf

    If Map_GetMapID() <> $MAP_ID_PIKEN Then
        LogError("Could not travel to Piken Square.")
        Return False
    EndIf

    LogInfo("Leaving Piken..")
    RunTo($PikenExitPath, 0)
    If GetPartyDead() Then Return False

    ; Already zoning or already outside: do not issue another move toward the gate.
    If Map_GetMapID() = $MAP_ID_PIKEN_ZONE Then
        Map_WaitMapIsLoaded()
        Sleep(1200)
        Return True
    EndIf

    If Map_GetInstanceInfo("Type") = $GC_I_MAP_TYPE_LOADING Then
        Map_WaitMapIsLoaded()
        Sleep(1200)
        If Map_GetMapID() = $MAP_ID_PIKEN_ZONE Then Return True
    EndIf

    If Map_GetMapID() <> $MAP_ID_PIKEN Or Map_GetInstanceInfo("Type") <> $GC_I_MAP_TYPE_OUTPOST Then
        LogError("Failed to leave Piken Square.")
        Return False
    EndIf

    ; One crossing. A second move to this coordinate is the walk back into town.
    Map_InitMapIsLoaded()
    Map_Move(-10252, 4417, 0)
    Map_WaitMapIsLoaded()
    Sleep(1200)

    If Map_GetMapID() <> $MAP_ID_PIKEN_ZONE Then
        LogError("Failed to leave Piken Square.")
        Return False
    EndIf

    Return True
EndFunc

Func CharrCombatPiken()
    If Not $BotRunning Then Return False

    If Map_GetMapID() <> $MAP_ID_PIKEN_ZONE Then
        If Not LeavePiken() Then Return False
    EndIf

    $RunTime = TimerInit()

    UseSummoningStone()
    PikenMoveFight(-9087, 5014)
    PikenMoveFight(-7477, 6041)

    Switch GetPrimaryProf()
        Case 6
            If Not GetPartyDead() Then BanditEmo()
            If Not GetPartyDead() Then CharBridgeEmo()
            If Not GetPartyDead() Then GrawlPikenEmo()
            If Not GetPartyDead() Then MiddleEmo()
            If Not GetPartyDead() Then RightCharEmo()
            If Not GetPartyDead() Then BossesPikenEmo()
        Case 4
            If Not GetPartyDead() Then BanditNecro()
            If Not GetPartyDead() Then CharBridgeNecro()
            If Not GetPartyDead() Then GrawlPikenNecro()
            If Not GetPartyDead() Then MiddleNecro()
            If Not GetPartyDead() Then RightCharNecro()
            If Not GetPartyDead() Then BossesPikenNecro()
        Case 2
            If Not GetPartyDead() Then BanditRanger()
            If Not GetPartyDead() Then CharBridgeRanger()
            If Not GetPartyDead() Then GrawlPikenRanger()
            If Not GetPartyDead() Then MiddleRanger()
            If Not GetPartyDead() Then RightCharRanger()
            If Not GetPartyDead() Then BossesPikenRanger()
    EndSwitch

    If GetPartyDead() Then
        LogWarn("You died because you couldn't fight your way out of a paper bag...")
        LogInfo("Returning to Piken...")
        UpdateStats()
        ReturnToPiken()
        Return False
    EndIf

    If CountSlots() < $invCheck Then
        LogInfo("Let's clear some room in our inventory before proceeding..")
        UpdateStats()
        Return False
    EndIf

    LogInfo("Run complete. Returning to Piken..")
    UpdateStats()
    Sleep(250)
    RndTravel($MAP_ID_PIKEN)
    Return True
EndFunc

Func ReturnToPiken()
    If Map_GetMapID() = $MAP_ID_PIKEN And Not GetPartyDead() Then Return True

    RndTravel($MAP_ID_PIKEN)
    Return Map_GetMapID() = $MAP_ID_PIKEN And Not GetPartyDead()
EndFunc

Func PikenSetup()
    If Map_GetMapID() <> $MAP_ID_PIKEN And Map_GetMapID() <> $MAP_ID_PIKEN_ZONE Then
        RndTravel($MAP_ID_PIKEN)
    EndIf

    Sleep(1000)

    Local $Pri = Agent_GetAgentInfo(-2, "Primary")
    If $Pri = 0 Then $Pri = Party_GetPartyProfessionInfo(-2, "Primary")
    Local $Sec = Agent_GetAgentInfo(-2, "Secondary")

    $gProf = ($Pri * 10) + $Sec
    $gDevonaRezUsed = False
    $gDevonaRezAttempt = 0

    Switch $Pri
        Case 6
            LogInfo("Loading E/Mo upkeep skills and build...")
            Sleep(500)
            Attribute_LoadSkillTemplate("OgNEoKfN+XgsihShNzVSLQC")
            Sleep(250)
            $gUpkeepSkills = $EmoUpkeep
            Sleep(1500)
            Return True
        Case 4
            LogInfo("Loading N/R upkeep skills and build...")
            Sleep(500)
            Attribute_LoadSkillTemplate("OAJUQqyaScF+ONTpNZCA0WAA")
            Sleep(250)
            $gUpkeepSkills = $NecroUpKeep
            Sleep(1500)
            Return True
        Case 2
            LogInfo("Loading R upkeep skills and build...")
            Sleep(500)
            Attribute_LoadSkillTemplate("OgAUYj7iz8F++1MWxXGA0WAA")
            Sleep(250)
            $gUpkeepSkills = $RangerUpKeep
            Sleep(1500)
            Return True
        Case Else
            LogWarn("We do not have a viable build setup for your profession.")
            LogStatus("Bot will now pause.")
            $BotRunning = False
            Return False
    EndSwitch
EndFunc

Func _AttackIfRanged($target)
    If $target = 0 Then Return
    Local $weapon = Agent_GetAgentInfo(-2, "WeaponItemType")
    If $weapon == $GC_I_TYPE_WAND Or $weapon == $GC_I_TYPE_STAFF Or $weapon == $GC_I_TYPE_BOW Then
        Agent_Attack($target)
    EndIf
EndFunc

; Walk the route, but fight with the normal rotation when something is in range.
; MoveUpkeepEx only refreshes slot 1 (Troll Unguent) and will run straight through packs.
Func PikenMoveFight($aX, $aY, $aFightRange = 1000)
    If GetPartyDead() Then Return False

    Local $tries = 0
    While ComputeDistanceSquared(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $aX, $aY) > (85 * 85) And Not GetPartyDead()
        If GetNumberOfFoesInRangeOfAgent(-2, $aFightRange) > 0 And $tries < 8 Then
            $tries += 1
            StayAlive_Kill(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), "EnemyFilter", $aFightRange)
            If GetPartyDead() Then Return False
            ContinueLoop
        EndIf

        If GetNumberOfFoesInRangeOfAgent(-2, $aFightRange) = 0 Then $tries = 0
        StayAlive()
        Map_Move($aX, $aY, 0)
        Sleep(100)
    WEnd

    Return Not GetPartyDead()
EndFunc

Func PikenFightNearby($aFilter, $aRange = 1050)
    If GetPartyDead() Then Return False
    Return StayAlive_Kill(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $aFilter, $aRange)
EndFunc

Func BanditEmo()
    LogInfo("Killing Bandits")

    If Not PikenMoveFight(-4574, 7599) Then Return False
    If Not PikenMoveFight(-1359, 7752) Then Return False

    Local $target = GetNearestBanditToAgent(-2, 850)
    _AttackIfRanged($target)

    If PikenFightNearby("BanditFilter", 2600) Then
        LogInfo("First group of bandits cleared.")
        Sleep(250)
        LogInfo("Picking up loot...")
        Sleep(250)
        PickUpLootInRange(1250)
    EndIf

    If GetPartyDead() Then Return False
EndFunc

Func BanditNecro()
    LogInfo("Killing Bandits")

    If Not PikenMoveFight(-4574, 7599) Then Return False
    If Not PikenMoveFight(-1359, 7752) Then Return False

    Local $target = GetNearestBanditToAgent(-2, 850)
    If $target <> 0 Then Agent_Attack($target)

    If PikenFightNearby("BanditFilter", 1050) Then
        LogInfo("First group of bandits cleared.")
        Sleep(250)
        LogInfo("Picking up loot...")
        Sleep(250)
        PickUpLootInRange(1250)
    EndIf

    If GetPartyDead() Then Return False
EndFunc

Func CharBridgeEmo()
    Do
        Sleep(250)
    Until GetEnergyPercent() > 0.8 Or GetPartyDead()

    If GetPartyDead() Then Return False
    If Not PikenMoveFight(1331, 7330) Then Return False

    LogInfo("Fighting the bridge charr...")
    If PikenFightNearby("CharrFilter", 1250) Then LogInfo("Bridge charr cleared.")

    If GetPartyDead() Then Return False
EndFunc

Func CharBridgeNecro()
    LogInfo("Clearing bridge charr...")

	If Not PikenMoveFight(1331, 7330) Then Return False

    Local $target = GetNearestCharrToAgent(-2, 1250)
    If $target <> 0 Then Agent_Attack($target)

    If PikenFightNearby("CharrFilter", 1250) Then
        LogInfo("Bridge charr cleared.")
    EndIf

    If GetPartyDead() Then Return False

    Return True
EndFunc

Func GrawlPikenEmo()
    If Not PikenMoveFight(5432, 743) Then Return False

    If GetNumberOfFoesInRangeOfAgent(-2, 2200) = 0 Then
        LogInfo("No Grawl found!")
        Return True
    EndIf

    If PikenFightNearby("EnemyFilter", 2200) Then
        LogInfo("Burnt Grawl, smells like smoores...")
        Sleep(250)
        LogInfo("Picking up loot?")
        Sleep(250)
        PickUpLootInRange(1650, 6182, 1034)
    EndIf

    If GetPartyDead() Then Return False
EndFunc

Func GrawlPikenNecro()
    If Not PikenMoveFight(5314, 129) Then Return False
    LogInfo("Checking for grawl...")

    If GetNumberOfFoesInRangeOfAgent(-2, 2200) = 0 Then
        LogInfo("No grawl found, moving on.")
        Return True
    EndIf

    LogInfo("Taking out the trash...")
    If PikenFightNearby("EnemyFilter", 2200) Then
        LogInfo("Grawl cleared.")
    EndIf
    If GetPartyDead() Then Return False
    Return True
EndFunc

Func MiddleEmo()
    LogInfo("hitting middle group...")
    If Not PikenMoveFight(2844, -1604) Then Return False

    Local $target = GetNearestCharrToAgent(-2, 1100)
    _AttackIfRanged($target)

    If Not PikenMoveFight(2537, -1590) Then Return False
    If Not PikenMoveFight(2214, -1983) Then Return False

    _AttackIfRanged($target)

    If PikenFightNearby("CharrFilter", 1150) Then LogInfo("Middle group cleared.")

    If GetPartyDead() Then Return False
EndFunc

Func MiddleNecro()
      LogInfo("hitting middle group...")
    If Not PikenMoveFight(2844, -1604) Then Return False

    Local $target = GetNearestCharrToAgent(-2, 1050)
    _AttackIfRanged($target)

    If Not PikenMoveFight(2537, -1590) Then Return False
    If Not PikenMoveFight(2214, -1983) Then Return False

    _AttackIfRanged($target)

    If PikenFightNearby("CharrFilter", 950) Then LogInfo("Middle group cleared.")

    If GetPartyDead() Then Return False
EndFunc

; No separate right-side group was recorded on the Piken route. Skip it so the boss pull still runs.
Func RightCharEmo()
    LogInfo("No right charr path recorded, moving on.")
    Return True
EndFunc

Func RightCharNecro()
    LogInfo("No right charr path recorded, moving on.")
    Return True
EndFunc

Func BossesPikenEmo()
    If Not PikenMoveFight(2140, -2242) Then Return False
    Local $timer = TimerInit()

    Do
        StayAlive()
        Sleep(100)
    Until GetNumberOfCharrInRangeOfXY(933, -3049, 800) < 6 Or GetPartyDead() Or TimerDiff($timer) > 1250

    If GetPartyDead() Then Return False

    LogInfo("Clearing boss group...")
    StayAlive_Kill(2244, -2452, "CharrFilter", 1650, 850)

    If GetPartyDead() Then Return False

    LogInfo("Picking up boss loot...")

    MoveTo(625.78, -3160.56)
    Sleep(750)

    PickUpLootInRange(2400,2795, -1536)
    Sleep(750)

    PickUpLootInRange(2400, 1838, -2657)
    Sleep(750)

    PickUpLootInRange(2400, 3038, -4186)

    If GetPartyDead() Then Return False

    LogInfo("Bosses complete.")
    Return True
EndFunc

Func BossesPikenNecro()
    If Not PikenMoveFight(1513, -2433) Then Return False
    Local $timer = TimerInit()

    Do
        StayAlive()
        Sleep(100)
    Until GetNumberOfCharrInRangeOfXY(933, -3049, 2050) < 6 Or GetPartyDead() Or TimerDiff($timer) > 1250

    If GetPartyDead() Then Return False

    LogInfo("Clearing boss group...")
    StayAlive_Kill(2253, -1832, "CharrFilter", 1850)

    If GetPartyDead() Then Return False

    LogInfo("Picking up boss loot...")

    LogInfo("Picking up boss loot...")

    MoveTo(625.78, -3160.56)
    Sleep(750)

    PickUpLootInRange(3000,2795, -1536)
    Sleep(750)

    PickUpLootInRange(3000, 1838, -2657)
    Sleep(750)

    PickUpLootInRange(3000, 3038, -4186)

    If GetPartyDead() Then Return False

    LogInfo("Bosses complete.")
    Return True
EndFunc

Func BanditRanger()
    LogInfo("Killing Bandits")

    If Not PikenMoveFight(-4574, 7599) Then Return False
    If Not PikenMoveFight(-1359, 7752) Then Return False

    Local $target = GetNearestBanditToAgent(-2,850)
    _AttackIfRanged($target)

    If PikenFightNearby("BanditFilter", 2600) Then
        LogInfo("First group of bandits cleared.")
        Sleep(250)
        LogInfo("Picking up loot...")
        Sleep(250)
        PickUpLootInRange(1250)
    EndIf

    If GetPartyDead() Then Return False
EndFunc

Func CharBridgeRanger()
    Do
        Sleep(250)
    Until GetEnergyPercent() > 0.8 Or GetPartyDead()

    If GetPartyDead() Then Return False
    If Not PikenMoveFight(1331, 7330) Then Return False

    LogInfo("Fighting the bridge charr...")
    If PikenFightNearby("CharrFilter",1050) Then LogInfo("Bridge charr cleared.")

    If GetPartyDead() Then Return False
EndFunc

Func GrawlPikenRanger()
    If Not PikenMoveFight(5432, 743) Then Return False

    If GetNumberOfFoesInRangeOfAgent(-2, 1250) = 0 Then
        LogInfo("No Grawl found!")
        Return True
    EndIf

    If PikenFightNearby("EnemyFilter", 2200) Then
        LogInfo("Burnt Grawl, smells like smoores...")
        Sleep(250)
        LogInfo("Picking up loot?")
        Sleep(250)
        PickUpLootInRange(1650, 6182, 1034)
    EndIf

    If GetPartyDead() Then Return False
EndFunc

Func MiddleRanger()
    LogInfo("hitting middle group...")
    If Not PikenMoveFight(2844, -1604) Then Return False

    Local $target = GetNearestCharrToAgent(-2, 1250)
    _AttackIfRanged($target)

    If Not PikenMoveFight(2537, -1590) Then Return False
    If Not PikenMoveFight(2214, -1983) Then Return False

    _AttackIfRanged($target)

    If PikenFightNearby("CharrFilter", 1000) Then LogInfo("Middle group cleared.")

    If GetPartyDead() Then Return False
EndFunc

; No separate right-side group was recorded on the Piken route. Skip it so the boss pull still runs.
Func RightCharRanger()
    LogInfo("No right charr path recorded, moving on.")
    Return True
EndFunc

Func BossesPikenRanger()
    If Not PikenMoveFight(2140, -2242) Then Return False
    Local $timer = TimerInit()

    Do
        StayAlive()
        Sleep(100)
    Until GetNumberOfCharrInRangeOfXY(933, -3049, 800) < 6 Or GetPartyDead() Or TimerDiff($timer) > 1250

    If GetPartyDead() Then Return False

    LogInfo("Clearing boss group...")
    StayAlive_Kill(2244, -2452, "CharrFilter", 1450)

    If GetPartyDead() Then Return False

    LogInfo("Picking up boss loot...")

    MoveTo(625.78, -3160.56)
    Sleep(750)

    PickUpLootInRange(2400, 2795, -1536)
    Sleep(750)

    PickUpLootInRange(2400, 1838, -2657)
    Sleep(750)

    PickUpLootInRange(2400, 3038, -4186)

    If GetPartyDead() Then Return False

    LogInfo("Bosses complete.")
    Return True
EndFunc
