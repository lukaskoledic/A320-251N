--[[
*****************************************************************************************
* Script Name : A333.ecam_fws150.lua
* Process: FWS Global EW/D Message Table
*
* Author Name :	Jim Gregory
*
* Revisions:
* -- DATE --  --- REV NO ---  --- DESCRIPTION -------------------------------------------
*
*
*
*
*
*****************************************************************************************
*       					     COPYRIGHT © 2021, 2022
*					 	   L A M I N A R   R E S E A R C H
*								  ALL RIGHTS RESERVED
*****************************************************************************************
--]]


--print("LOAD: A333.ecam_fws150.lua")

--*************************************************************************************--
--** 					              XLUA GLOBALS              				     **--
--*************************************************************************************--

--[[

SIM_PERIOD: this contains the duration of the current frame in seconds (so it is always a
fraction).  Use this to normalize rates,  e.g. to add 3 units of fuel per second in a
per-frame callback you’d do fuel = fuel + 3 * SIM_PERIOD.


IN_REPLAY: evaluates to 0 if replay is off, 1 if replay mode is on

--]]


--*************************************************************************************--
--** 					               CONSTANTS                    				 **--
--*************************************************************************************--



--*************************************************************************************--
--** 					            GLOBAL VARIABLES                				 **--
--*************************************************************************************--

--name, itemGroup, itemTitle, warningTitle, itemGfx, warningGfx, titleColor, zone, failType, level, master, sysPage, aural, priority


-----------------------------------    Z O N E  0    ------------------------------------


-----| EWD ZONE 0 (LEFT) PRIMARY & INDEPENEDENT FAILURES

A333_ewd_msg.FLAP_LEVER_NOT_ZERO = newEWDwarningMessage('FLAP_LEVER_NOT_ZERO', 'F/CTL$1', 'F/CTL', 'FLAP LVR NOT ZERO', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1010)
A333_ewd_msg.FLAP_LEVER_NOT_ZERO.Inhibit = {1,1,1,1,1,0,1,1,1,1}
A333_ewd_msg.FLAP_LEVER_NOT_ZERO.CmdInputs = ':CLR:RCL:C:EC:'

A333_ewd_msg.OVER_SPEED_VFE1 = newEWDwarningMessage('OVER_SPEED_VFE1', 'OVER SPEED$1', 'OVER SPEED', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1021)
A333_ewd_msg.OVER_SPEED_VFE1.Inhibit = {0,1,1,1,0,0,0,1,1,1}
A333_ewd_msg.OVER_SPEED_VFE1.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.OVER_SPEED_VFE1.MsgLine = {
	{MsgColor = 0, MsgText = " -VFE................177", MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.OVER_SPEED_VFE2 = newEWDwarningMessage('OVER_SPEED_VFE2', 'OVER SPEED$2', 'OVER SPEED', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1022)
A333_ewd_msg.OVER_SPEED_VFE2.Inhibit = {0,1,1,1,0,0,0,1,1,1}
A333_ewd_msg.OVER_SPEED_VFE2.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.OVER_SPEED_VFE2.MsgLine = {
	{MsgColor = 0, MsgText = " -VFE................185", MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.OVER_SPEED_VFE3 = newEWDwarningMessage('OVER_SPEED_VFE3', 'OVER SPEED$3', 'OVER SPEED', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1023)
A333_ewd_msg.OVER_SPEED_VFE3.Inhibit = {0,1,1,1,0,0,0,1,1,1}
A333_ewd_msg.OVER_SPEED_VFE3.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.OVER_SPEED_VFE3.MsgLine = {
	{MsgColor = 0, MsgText = " -VFE................200", MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.OVER_SPEED_VFE4 = newEWDwarningMessage('OVER_SPEED_VFE4', 'OVER SPEED$4', 'OVER SPEED', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1024)
A333_ewd_msg.OVER_SPEED_VFE4.Inhibit = {0,1,1,1,0,0,0,1,1,1}
A333_ewd_msg.OVER_SPEED_VFE4.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.OVER_SPEED_VFE4.MsgLine = {
	{MsgColor = 0, MsgText = " -VFE................200", MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.OVER_SPEED_VFE5 = newEWDwarningMessage('OVER_SPEED_VFE5', 'OVER SPEED$5', 'OVER SPEED', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1024)
A333_ewd_msg.OVER_SPEED_VFE5.Inhibit = {0,1,1,1,0,0,0,1,1,1}
A333_ewd_msg.OVER_SPEED_VFE5.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.OVER_SPEED_VFE5.MsgLine = {
	{MsgColor = 0, MsgText = " -VFE................215", MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.OVER_SPEED_VFE6 = newEWDwarningMessage('OVER_SPEED_VFE6', 'OVER SPEED$6', 'OVER SPEED', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1024)
A333_ewd_msg.OVER_SPEED_VFE6.Inhibit = {0,1,1,1,0,0,0,1,1,1}
A333_ewd_msg.OVER_SPEED_VFE6.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.OVER_SPEED_VFE6.MsgLine = {
	{MsgColor = 0, MsgText = " -VFE................230", MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.OVER_SPEED_VLE = newEWDwarningMessage('OVER_SPEED_VLE', 'OVER SPEED$7', 'OVER SPEED', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1027)
A333_ewd_msg.OVER_SPEED_VLE.Inhibit = {0,1,1,1,0,0,0,1,1,1}
A333_ewd_msg.OVER_SPEED_VLE.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.OVER_SPEED_VLE.MsgLine = {
	{MsgColor = 0, MsgText = " -VLE...........280/0.67", MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.OVER_SPEED_VMO_MMO = newEWDwarningMessage('OVER_SPEED_VMO_MMO', 'OVER SPEED$8', 'OVER SPEED', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1028)
A333_ewd_msg.OVER_SPEED_VMO_MMO.Inhibit = {0,1,1,1,0,0,0,1,1,1}
A333_ewd_msg.OVER_SPEED_VMO_MMO.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.OVER_SPEED_VMO_MMO.MsgLine = {
	{MsgColor = 0, MsgText = " -VMO/MMO.......350/0.82", MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ENG_DUAL_FAULT = newEWDwarningMessage('ENG_DUAL_FAULT', 'ENG $1', 'ENG', 'DUAL FAILURE', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1100)
A333_ewd_msg.ENG_DUAL_FAULT.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_DUAL_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_DUAL_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ENG MODE SEL.......IGN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVERS........IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' OPTIMUM RELIGHT SPD.300', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -EMER ELEC PWR...MAN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -VHF1/HF1/ATC1......USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -VHF1/ATC1..........USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FAC 1......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '.IF NO RELIGHT AFTER 30S', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTERS.OFF 30S/ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '   .IF UNSUCCESSFUL :   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -APU (IF AVAIL)...START', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -WING ANTI ICE......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -APU BLEED...........ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTERS.OFF 30S/ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' OPTIMUM SPEED.....G DOT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '     .EARLY IN APPR :   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -CAB SECURE.......ORDER', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FOR LDG.....USE FLAP 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '   .AT 5000 FT AGL :    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L/G.........GRVTY EXTN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' TARGET SPEED......150KT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '    .AT TOUCH DOWN :    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTERS........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -APU MASTER SW......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -EVAC..........INITIATE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BAT 1+2............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ENG_1_FIRE = newEWDwarningMessage('ENG_1_FIRE', 'ENG 1 FIRE$1', 'ENG 1', 'FIRE', 1, 1, 0, 0, 1, 3, 1, 1, 1, 1200)
A333_ewd_msg.ENG_1_FIRE.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_1_FIRE.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_1_FIRE.MsgLine = {
	{MsgColor = 4, MsgText = ' -THR LEVER 1.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVERS........IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '  .WHEN A/C IS STOPPED: ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -PARKING BRAKE.......ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 1.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG 1 FIRE P/B....PUSH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' -AGENT 1 AFT 10S..DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 2..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 2.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ATC.............NOTIFY', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -CABIN CREW.......ALERT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '   .IF FIRE AFTER 30S:  ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 2..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '     .IF EVAC REQD:     ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -EVAC COMMAND........ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -APU MASTER SW......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BAT 1+2............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ENG_2_FIRE = newEWDwarningMessage('ENG_2_FIRE', 'ENG 2 FIRE$1', 'ENG 2', 'FIRE', 1, 1, 0, 0, 1, 3, 1, 1, 1, 1210)
A333_ewd_msg.ENG_2_FIRE.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_2_FIRE.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_2_FIRE.MsgLine = {
	{MsgColor = 4, MsgText = ' -THR LEVER 2.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVERS........IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '  .WHEN A/C IS STOPPED: ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -PARKING BRAKE.......ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 2.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG 2 FIRE P/B....PUSH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' -AGENT 1 AFT 10S..DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 2..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 1.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ATC.............NOTIFY', MsgVisible = 0, MsgCleared = 0, MsgStatus = 1},
	{MsgColor = 4, MsgText = ' -CABIN CREW.......ALERT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '   .IF FIRE AFTER 30S:  ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 2..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '     .IF EVAC REQD:     ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -EVAC COMMAND........ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -APU MASTER SW......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BAT 1+2............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.APU_FIRE = newEWDwarningMessage('APU_FIRE', 'APU FIRE$1', 'APU', 'FIRE', 1, 1, 0, 0, 1, 3, 1, 8, 1, 1220)
A333_ewd_msg.APU_FIRE.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.APU_FIRE.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.APU_FIRE.MsgLine = {
	{MsgColor = 4, MsgText = ' -APU FIRE P/B......PUSH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT AFT %2dS...DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT............DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -MASTER SW..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}





A333_ewd_msg.SLATS_CONFIG = newEWDwarningMessage('SLATS_CONFIG', 'CONFIG$1', 'CONFIG', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1300)
A333_ewd_msg.SLATS_CONFIG.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.SLATS_CONFIG.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.SLATS_CONFIG.MsgLine = {
	{MsgColor = 0, MsgText = 'SLATS NOT IN T.O CONFIG ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}


A333_ewd_msg.FLAPS_CONFIG = newEWDwarningMessage('FLAPS_CONFIG', 'CONFIG$2', 'CONFIG', '', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1310)
A333_ewd_msg.FLAPS_CONFIG.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.FLAPS_CONFIG.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.FLAPS_CONFIG.MsgLine = {
	{MsgColor = 0, MsgText = 'FLAPS NOT IN T.O CONFIG ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}


A333_ewd_msg.SPD_BRK_CONFIG = newEWDwarningMessage('SPD_BRK_CONFIG', 'CONFIG$3', 'CONFIG', '', 1, 0, 0, 0, 1, 3, 1, 12, 1, 1320)
A333_ewd_msg.SPD_BRK_CONFIG.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.SPD_BRK_CONFIG.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.SPD_BRK_CONFIG.MsgLine = {
	{MsgColor = 0, MsgText = 'SPD BRK NOT RETRACTED   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}


A333_ewd_msg.PITCH_TRIM_CONFIG = newEWDwarningMessage('PITCH_TRIM_CONFIG', 'CONFIG$4', 'CONFIG', 'PITCH TRIM', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1330)
A333_ewd_msg.PITCH_TRIM_CONFIG.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.PITCH_TRIM_CONFIG.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.PITCH_TRIM_CONFIG.MsgLine = {
	{MsgColor = 0, MsgText = '    NOT IN T.O RANGE    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}


A333_ewd_msg.RUDDER_TRIM_CONFIG = newEWDwarningMessage('RUDDER_TRIM_CONFIG', 'CONFIG$8', 'CONFIG', 'RUD TRIM', 1, 0, 0, 0, 1, 3, 1, 12, 1, 1340)
A333_ewd_msg.RUDDER_TRIM_CONFIG.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.RUDDER_TRIM_CONFIG.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.RUDDER_TRIM_CONFIG.MsgLine = {
	{MsgColor = 0, MsgText = '    NOT IN T.O RANGE    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.PARK_BRK_ON_CONFIG = newEWDwarningMessage('PARK_BRK_ON_CONFIG', 'CONFIG$5', 'CONFIG', 'PARK BRK ON', 1, 0, 0, 0, 1, 3, 1, 0, 1, 1350)
A333_ewd_msg.PARK_BRK_ON_CONFIG.Inhibit = {1,0,0,0,1,1,1,1,1,1}
A333_ewd_msg.PARK_BRK_ON_CONFIG.CmdInputs = ':CLR:RCL:C:EC:'





-- A320 CABIN PRESS (A333.cabpress, see A333.ecam_fws200)
A333_ewd_msg.CAB_PR_SYS_12_FAULT = newEWDwarningMessage('CAB_PR_SYS_12_FAULT', 'CAB PR$1', 'CAB PR', 'SYS 1+2 FAULT', 1, 0, 1, 0, 1, 2, 2, 5, 2, 2910)
A333_ewd_msg.CAB_PR_SYS_12_FAULT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.CAB_PR_SYS_12_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.CAB_PR_SYS_12_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -MODE SEL...........MAN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -MAN V/S CTL....AS RQRD', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.CAB_PR_LDG_ELEV_FAULT = newEWDwarningMessage('CAB_PR_LDG_ELEV_FAULT', 'CAB PR$1', 'CAB PR', 'LDG ELEV FAULT', 1, 0, 1, 0, 1, 2, 2, 5, 2, 2920)
A333_ewd_msg.CAB_PR_LDG_ELEV_FAULT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.CAB_PR_LDG_ELEV_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.CAB_PR_LDG_ELEV_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -LDG ELEV....MAN ADJUST', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.EXCESS_CAB_ALT = newEWDwarningMessage('EXCESS_CAB_ALT', 'CAB PR$1', 'CAB PR', 'EXCESS CAB ALT', 1, 0, 0, 0, 1, 3, 1, 3, 1, 2900)
A333_ewd_msg.EXCESS_CAB_ALT.Inhibit = {0,1,1,1,1,0,1,1,1,1}
A333_ewd_msg.EXCESS_CAB_ALT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.EXCESS_CAB_ALT.MsgLine = {
	{MsgColor = 3, MsgText = ' -CREW OXY MASK.......ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -DESCENT.......INITIATE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF RAPID DECOMPRESSION', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' EMER DESCENT FL 100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVERS........IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -SPD BRK...........FULL', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' SPD.....MAX/APPROPRIATE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -SIGNS...............ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MODE...........IGN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ATC............ NOTIFY', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF CAB ALT>14000FT:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -PAX OXY MASKS...MAN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}





A333_ewd_msg.ENG_1_OIL_LO_PR = newEWDwarningMessage('ENG_1_OIL_LO_PR', 'ENG 1$2', 'ENG 1', 'OIL LO PR', 2, 2, 0, 0, 1, 3, 1, 1, 1, 3010)
A333_ewd_msg.ENG_1_OIL_LO_PR.Inhibit = {1,0,0,0,0,0,0,0,0,1}
A333_ewd_msg.ENG_1_OIL_LO_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_1_OIL_LO_PR.MsgLine = {
	{MsgColor = 3, MsgText = ' .IF OIL PR < 25 PSI :  ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVER 1.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 1.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}




A333_ewd_msg.ENG_2_OIL_LO_PR = newEWDwarningMessage('ENG_2_OIL_LO_PR', 'ENG 2$2', 'ENG 2', 'OIL LO PR', 2, 2, 0, 0, 1, 3, 1, 1, 1, 3015)
A333_ewd_msg.ENG_2_OIL_LO_PR.Inhibit = {1,0,0,0,0,0,0,0,0,1}
A333_ewd_msg.ENG_2_OIL_LO_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_2_OIL_LO_PR.MsgLine = {
	{MsgColor = 3, MsgText = ' .IF OIL PR < 25 PSI :  ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVER 2.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 2.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}




A333_ewd_msg.L_R_ELEV_FAULT = newEWDwarningMessage('L_R_ELEV_FAULT', 'F/CTL$2', 'F/CTL', 'L+R ELEV FAULT', 1, 0, 0, 0, 1, 3, 1, 12, 1, 3100)
A333_ewd_msg.L_R_ELEV_FAULT.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.L_R_ELEV_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.L_R_ELEV_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' MAX SPEED.......320/.77', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -MAN PITCH TRIM.....USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -SPD BRK......DO NO USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}




A333_ewd_msg.GEAR_NOT_DOWN = newEWDwarningMessage('GEAR_NOT_DOWN', 'L/G$1', 'L/G', 'GEAR NOT DOWN', 1, 0, 0, 0, 1, 3, 1, 0, 1, 4000)
A333_ewd_msg.GEAR_NOT_DOWN.Inhibit = {0,0,1,1,1,0,0,0,0,0}
A333_ewd_msg.GEAR_NOT_DOWN.CmdInputs = ':CLR:RCL:EC:'




A333_ewd_msg.GEAR_NOT_DOWNLOCKED = newEWDwarningMessage('GEAR_NOT_DOWNLOCKED', 'L/G$3', 'L/G', 'GEAR NOT DOWNLOCKED', 1, 0, 0, 0, 2, 3, 1, 11, 1, 4010)
A333_ewd_msg.GEAR_NOT_DOWNLOCKED.Inhibit = {0,0,1,1,1,0,0,0,0,0}
A333_ewd_msg.GEAR_NOT_DOWNLOCKED.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.GEAR_NOT_DOWNLOCKED.MsgLine = {
	{MsgColor = 4, MsgText = ' -L/G............RECYCLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '    .IF UNSUCCESSFUL :  ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' -L/G.........GRVTY EXTN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}









--name, itemGroup, itemTitle, warningTitle,        itemGfx, warningGfx, titleColor, zone, failType, level, master, sysPage, aural, priority

A333_ewd_msg.AP_OFF_UNVOLUNTARY = newEWDwarningMessage('AP_OFF_UNVOLUNTARY', 'AUTO FLT$1', 'AUTO FLT', 'AP OFF', 1, 0, 0, 0, 1, 3, 0, 0, 4, 4015)
A333_ewd_msg.AP_OFF_UNVOLUNTARY.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AP_OFF_UNVOLUNTARY.CmdInputs = ':CLR:RCL:EC:'

A333_ewd_msg.AP_OFF_MW_UNVOLUNTARY = newEWDwarningMessage('AP_OFF_MW_UNVOLUNTARY', '', '', '', 0, 0, 0, 0, 1, 3, 1, 0, 0, 4017)
A333_ewd_msg.AP_OFF_MW_UNVOLUNTARY.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AP_OFF_MW_UNVOLUNTARY.CmdInputs = ':CLR:RCL:C:EC:'

A333_ewd_msg.AP_OFF_MW_VOLUNTARY = newEWDwarningMessage('AP_OFF_MW_VOLUNTARY', '', '', '', 0, 0, 0, 0, 1, 3, 0, 0, 0, 4020)
A333_ewd_msg.AP_OFF_MW_VOLUNTARY.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AP_OFF_MW_VOLUNTARY.CmdInputs = ':C:EC:'

A333_ewd_msg.CAVALRY_CHARGE_VOLUNTARY_DISC = newEWDwarningMessage('CAVALRY_CHARGE_VOLUNTARY_DISC', '', '', '', 0, 0, 0, 0, 1, 3, 0, 0, 3, 4022)
A333_ewd_msg.CAVALRY_CHARGE_VOLUNTARY_DISC.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.CAVALRY_CHARGE_VOLUNTARY_DISC.CmdInputs = ':C:EC:'










A333_ewd_msg.FWD_CARGO_SMOKE = newEWDwarningMessage('FWD_CARGO_SMOKE', 'SMOKE$1', 'SMOKE', 'FWD CARGO SMOKE', 1, 0, 0, 0, 1, 3, 1, 9, 1, 4050)
A333_ewd_msg.FWD_CARGO_SMOKE.Inhibit = {0,0,0,1,1,0,1,1,0,0}
A333_ewd_msg.FWD_CARGO_SMOKE.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.FWD_CARGO_SMOKE.MsgLine = {
	{MsgColor = 4, MsgText = ' -FWD ISOL VALVE.....OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT............DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT1...........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AFT_CARGO_SMOKE = newEWDwarningMessage('AFT_CARGO_SMOKE', 'SMOKE$1', 'SMOKE', 'AFT CARGO SMOKE', 1, 0, 0, 0, 1, 3, 1, 9, 1, 4060)
A333_ewd_msg.AFT_CARGO_SMOKE.Inhibit = {0,0,0,1,1,0,1,1,0,0}
A333_ewd_msg.AFT_CARGO_SMOKE.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AFT_CARGO_SMOKE.MsgLine = {
	{MsgColor = 4, MsgText = ' -AFT ISOL VALVE.....OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT............DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT1...........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}










A333_ewd_msg.ELEC_EMER_CONFIG = newEWDwarningMessage('ELEC_EMER_CONFIG', 'ELEC$1', 'ELEC', 'EMER CONFIG', 1, 2, 0, 0, 1, 3, 1, 5, 1, 4200)
A333_ewd_msg.ELEC_EMER_CONFIG.Inhibit = {0,0,0,1,0,0,0,1,0,0}
A333_ewd_msg.ELEC_EMER_CONFIG.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ELEC_EMER_CONFIG.MsgLine = {
	{MsgColor = 4, MsgText = ' MIN RAT SPEED.....140KT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -GEN 1+2....OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '   .IF UNSUCCESSFUL :   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BUS TIE............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -GEN 1+2....OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -EMER ELEC PWR...MAN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MODE SEL.......IGN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -VHF1/ATC1..........USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -VHF1/HF1/ATC1......USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -APPR NAVAID....ON RMP1', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -IR 2+3(IF IR1 OK)..OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' AVOID ICING CONDITIONS ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' FUEL GRVTY FEED        ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' PROC:GRVTY FUEL FEEDING', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '.IF TIME TO LDG > 5 MN :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L/G.................UP', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -EMER ELEC PWR...MAN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -APU MASTER SW......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FAC 1......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -VENT EXTRACT......OVRD', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
	--{MsgColor = 4, MsgText = ' -LDG ELEV....MAN ADJUST', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0} -- TODO: NOT MODELED
}












A333_ewd_msg.HYD_BY_SYS_LO_PR = newEWDwarningMessage('HYD_BY_SYS_LO_PR', 'HYD$1', 'HYD', 'B+Y SYS LO PR', 1, 2, 0, 0, 2, 3, 1, 6, 1, 4300)
A333_ewd_msg.HYD_BY_SYS_LO_PR.Inhibit = {0,0,0,1,1,0,0,0,0,0}
A333_ewd_msg.HYD_BY_SYS_LO_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_BY_SYS_LO_PR.MsgLine = {
	{MsgColor = 4, MsgText = ' MIN RAT SPEED.....140KT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -YELLOW ELEC PUMP....ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -RAT.............MAN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BLUE ELEC PUMP.....OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -YELLOW ENG 2 PUMP..OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED......320/.77 ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MANEUVER WITH CARE     ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.HYD_GB_SYS_LO_PR = newEWDwarningMessage('HYD_GB_SYS_LO_PR', 'HYD$1', 'HYD', 'G+B SYS LO PR', 1, 2, 0, 0, 2, 3, 1, 6, 1, 4305)
A333_ewd_msg.HYD_GB_SYS_LO_PR.Inhibit = {0,0,0,1,1,0,0,0,0,0}
A333_ewd_msg.HYD_GB_SYS_LO_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_GB_SYS_LO_PR.MsgLine = {
	{MsgColor = 4, MsgText = ' MIN RAT SPEED.....140KT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -RAT.............MAN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BLUE ELEC PUMP.....OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -GREEN ENG 1 PUMP...OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MANEUVER WITH CARE     ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}


A333_ewd_msg.HYD_GY_SYS_LO_PR = newEWDwarningMessage('HYD_GY_SYS_LO_PR', 'HYD$1', 'HYD', 'G+Y SYS LO PR', 1, 2, 0, 0, 2, 3, 1, 6, 1, 4310)
A333_ewd_msg.HYD_GY_SYS_LO_PR.Inhibit = {0,0,0,1,1,0,0,0,0,0}
A333_ewd_msg.HYD_GY_SYS_LO_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_GY_SYS_LO_PR.MsgLine = {
	{MsgColor = 4, MsgText = ' -GREEN ENG 1 PUMP...OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -YELLOW ENG 2 PUMP..OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -PTU................OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},		-- A320: the PTU off before the yellow elec pump
	{MsgColor = 4, MsgText = ' -YELLOW ELEC PUMP....ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED......320/.77 ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MANEUVER WITH CARE     ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}






A333_ewd_msg.ENG_1_REVERSE_UNLOCKED = newEWDwarningMessage('ENG_1_REVERSE_UNLOCKED', 'ENG1$3', 'ENG 1', 'REVERSE UNLOCKED', 1, 0, 1, 0, 1, 2, 2, 0, 2, 4400)
A333_ewd_msg.ENG_1_REVERSE_UNLOCKED.Inhibit = {0,0,0,0,0,0,0,1,0,0}
A333_ewd_msg.ENG_1_REVERSE_UNLOCKED.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_1_REVERSE_UNLOCKED.MsgLine = {
	{MsgColor = 1, MsgText = 'ENG 1 AT IDLE           ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVER 1.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED.......300/.78', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '      .IF BUFFET :      ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED...........240', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 1.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -RUD TRIM........FULL R', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -CONTROL HDG WITH ROLL ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ENG_1_FAIL = newEWDwarningMessage('ENG_1_FAIL', 'ENG 1$3', 'ENG 1', 'FAIL', 1, 2, 1, 0, 1, 2, 2, 0, 2, 4500)
A333_ewd_msg.ENG_1_FAIL.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_1_FAIL.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_1_FAIL.MsgLine = {
	{MsgColor = 4, MsgText = ' -ENG MODE SEL.......IGN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVER 1.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '.IF NO RELIGHT AFTER 30S', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 1.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '      .IF DAMAGE:       ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG 1 FIRE P/B....PUSH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '-AGENT 1 AFT 10S...DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '     .IF NO DAMAGE:     ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG 1 RELIGHT.INITIATE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ENG_1_OIL_HI_TEMP = newEWDwarningMessage('ENG_1_OIL_HI_TEMP', 'ENG 1$3', 'ENG 1', 'OIL HI TEMP', 1, 0, 1, 0, 1, 2, 2, 1, 2, 4510)
A333_ewd_msg.ENG_1_OIL_HI_TEMP.Inhibit = {0,0,0,1,1,0,1,1,0,0}
A333_ewd_msg.ENG_1_OIL_HI_TEMP.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_1_OIL_HI_TEMP.MsgLine = {
	{MsgColor = 4, MsgText = ' -THR LEVER 1.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 1.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}


A333_ewd_msg.ENG_1_SHUT_DOWN = newEWDwarningMessage('ENG_1_SHUT_DOWN', 'ENG 1$3', 'ENG 1', 'SHUT DOWN', 2, 2, 1, 0, 2, 2, 2, 0, 2, 4520)
A333_ewd_msg.ENG_1_SHUT_DOWN.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_1_SHUT_DOWN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_1_SHUT_DOWN.MsgLine = {
	{MsgColor = 4, MsgText = ' -PACK 1.............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -X BLEED...........OPEN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MOD SEL........IGN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FUEL X FEED.........ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '     .IF BUFFET :       ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -MAX SPEED..........240', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -X BLEED...........SHUT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -WING ANTI ICE......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AVOID ICING CONDITIONS', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}



A333_ewd_msg.ENG_2_REVERSE_UNLOCKED = newEWDwarningMessage('ENG_2_REVERSE_UNLOCKED', 'ENG2$3', 'ENG 2', 'REVERSE UNLOCKED', 1, 0, 1, 0, 1, 2, 2, 0, 2, 4600)
A333_ewd_msg.ENG_2_REVERSE_UNLOCKED.Inhibit = {0,0,0,0,0,0,0,1,0,0}
A333_ewd_msg.ENG_2_REVERSE_UNLOCKED.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_2_REVERSE_UNLOCKED.MsgLine = {
	{MsgColor = 1, MsgText = 'ENG 2 AT IDLE           ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVER 2.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED.......300/.78', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '      .IF BUFFET :      ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED...........240', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 2.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -RUD TRIM........FULL L', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -CONTROL HDG WITH ROLL ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}



A333_ewd_msg.ENG_2_FAIL = newEWDwarningMessage('ENG_2_FAIL', 'ENG 2$3', 'ENG 2', 'FAIL', 1, 2, 1, 0, 1, 2, 2, 0, 2, 4610)
A333_ewd_msg.ENG_2_FAIL.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_2_FAIL.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_2_FAIL.MsgLine = {
	{MsgColor = 4, MsgText = ' -ENG MODE SEL.......IGN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -THR LEVER 2.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '.IF NO RELIGHT AFTER 30S', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 2.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '      .IF DAMAGE:       ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG 2 FIRE P/B....PUSH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1 AFT 10S..DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AGENT 1..........DISCH', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '     .IF NO DAMAGE:     ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG 1 RELIGHT.INITIATE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ENG_2_OIL_HI_TEMP = newEWDwarningMessage('ENG_2_OIL_HI_TEMP', 'ENG 2$3', 'ENG 2', 'OIL HI TEMP', 1, 0, 1, 0, 1, 2, 2, 1, 2, 4620)
A333_ewd_msg.ENG_2_OIL_HI_TEMP.Inhibit = {0,0,0,1,1,0,1,1,0,0}
A333_ewd_msg.ENG_2_OIL_HI_TEMP.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_2_OIL_HI_TEMP.MsgLine = {
	{MsgColor = 4, MsgText = ' -THR LEVER 2.......IDLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 2.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ENG_2_SHUT_DOWN = newEWDwarningMessage('ENG_2_SHUT_DOWN', 'ENG 2$3', 'ENG 2', 'SHUT DOWN', 2, 2, 1, 0, 2, 2, 2, 0, 2, 4630)
A333_ewd_msg.ENG_2_SHUT_DOWN.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_2_SHUT_DOWN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_2_SHUT_DOWN.MsgLine = {
	{MsgColor = 4, MsgText = ' -PACK 1.............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -PACK 2.............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -X BLEED...........OPEN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MOD SEL........IGN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FUEL X FEED.........ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '     .IF BUFFET :       ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -MAX SPEED..........240', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -X BLEED...........SHUT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -WING ANTI ICE......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AVOID ICING CONDITIONS', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}









A333_ewd_msg.ENG_1_HUNG_START = newEWDwarningMessage('ENG_1_HUNG_START', 'ENG 1$B', 'ENG 1', 'START FAULT', 1, 0, 1, 0, 1, 2, 2, 1, 2, 4700)
A333_ewd_msg.ENG_1_HUNG_START.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.ENG_1_HUNG_START.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_1_HUNG_START.MsgLine = {
	{MsgColor = 1, MsgText = ' -HUNG START            ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AUTO CRANK IN PROGRESS', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -MAN START..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 1.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}




A333_ewd_msg.ENG_2_HUNG_START = newEWDwarningMessage('ENG_2_HUNG_START', 'ENG 2$B', 'ENG 2', 'START FAULT', 1, 0, 1, 0, 1, 2, 2, 1, 2, 4700)
A333_ewd_msg.ENG_2_HUNG_START.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.ENG_2_HUNG_START.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_2_HUNG_START.MsgLine = {
	{MsgColor = 1, MsgText = ' -HUNG START            ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AUTO CRANK IN PROGRESS', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -MAN START..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ENG MASTER 2.......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}









A333_ewd_msg.ENG_1_OIL_LO_TEMP = newEWDwarningMessage('ENG_1_OIL_LO_TEMP', 'ENG 1$C', 'ENG 1', 'OIL LO TEMP', 1, 0, 1, 0, 1, 2, 2, 1, 2, 4900)
A333_ewd_msg.ENG_1_OIL_LO_TEMP.Inhibit = {1,0,0,1,1,1,1,1,1,1}
A333_ewd_msg.ENG_1_OIL_LO_TEMP.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_1_OIL_LO_TEMP.MsgLine = {
	{MsgColor = 4, MsgText = ' -DELAY T.O.	          ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' AVOIND HI POWER        ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}




A333_ewd_msg.ENG_2_OIL_LO_TEMP = newEWDwarningMessage('ENG_2_OIL_LO_TEMP', 'ENG 2$C', 'ENG 2', 'OIL LO TEMP', 1, 0, 1, 0, 1, 2, 2, 1, 2, 4900)
A333_ewd_msg.ENG_2_OIL_LO_TEMP.Inhibit = {1,0,0,1,1,1,1,1,1,1}
A333_ewd_msg.ENG_2_OIL_LO_TEMP.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_2_OIL_LO_TEMP.MsgLine = {
	{MsgColor = 4, MsgText = ' -DELAY T.O.	          ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' AVOID HI POWER         ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}







A333_ewd_msg.DC_EMER_CONFIG = newEWDwarningMessage('DC_EMER_CONFIG', 'ELEC$2', 'ELEC', 'DC EMER CONFIG', 1, 2, 1, 0, 1, 2, 2, 5, 2, 5000)
A333_ewd_msg.DC_EMER_CONFIG.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.DC_EMER_CONFIG.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DC_EMER_CONFIG.MsgLine = {
	{MsgColor = 4, MsgText = ' -EMER ELEC PWR.......ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.DC_BUS_1_2_OFF = newEWDwarningMessage('DC_BUS_1_2_OFF', 'ELEC$2', 'ELEC', 'DC BUS 1+2 OFF', 1, 2, 1, 0, 2, 2, 2, 5, 2, 5005)
A333_ewd_msg.DC_BUS_1_2_OFF.Inhibit = {0,0,0,1,0,0,0,1,0,0}
A333_ewd_msg.DC_BUS_1_2_OFF.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DC_BUS_1_2_OFF.MsgLine = {
	{MsgColor = 4, MsgText = ' -EXTRACT...........OVRD', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BARO REF.........CHECK', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' AVOID ICING CONDITIONS ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX BRK........1000 PSI', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}






A333_ewd_msg.DOORS_NOT_CLOSED = newEWDwarningMessage('DOORS_NOT_CLOSED', 'L/G$4', 'L/G', 'DOORS NOT CLOSED', 1, 0, 1, 0, 1, 2, 2, 11, 2, 6500)
A333_ewd_msg.DOORS_NOT_CLOSED.Inhibit = {1,0,1,1,1,0,0,1,1,1}
A333_ewd_msg.DOORS_NOT_CLOSED.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOORS_NOT_CLOSED.MsgLine = {
	{MsgColor = 4, MsgText = ' -L/G............RECYCLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '    .IF UNSUCCESSFUL :  ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED.......250/.55', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.GEAR_NOT_UPLOCKED = newEWDwarningMessage('GEAR_NOT_UPLOCKED', 'L/G$4', 'L/G', 'GEAR NOT UPLOCKED', 1, 0, 1, 0, 1, 2, 2, 11, 2, 6505)
A333_ewd_msg.GEAR_NOT_UPLOCKED.Inhibit = {0,0,1,1,0,0,1,1,1,1}
A333_ewd_msg.GEAR_NOT_UPLOCKED.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.GEAR_NOT_UPLOCKED.MsgLine = {
	{MsgColor = 4, MsgText = ' MAX SPEED.......220/.54', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L/G............RECYCLE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '    .IF UNSUCCESSFUL :  ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L/G...............DOWN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED.......250/.55', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' AVOID EXCESS G FACTOR  ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.GEAR_UPLOCK_FAULT = newEWDwarningMessage('GEAR_UPLOCK_FAULT', 'L/G$4', 'L/G', 'GEAR UPLOCK FAULT', 1, 0, 1, 0, 1, 2, 2, 11, 2, 6510)
A333_ewd_msg.GEAR_UPLOCK_FAULT.Inhibit = {0,0,0,1,0,0,0,0,0,0}
A333_ewd_msg.GEAR_UPLOCK_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.GEAR_UPLOCK_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -L/G..........KEEP DOWN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED.......250/.55', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.SHOCK_ABSORBER_FAULT = newEWDwarningMessage('SHOCK_ABSORBER_FAULT', 'L/G$4', 'L/G', 'SHOCK ABSORBER FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6520)
A333_ewd_msg.SHOCK_ABSORBER_FAULT.Inhibit = {1,0,1,1,0,0,0,0,0,0}
A333_ewd_msg.SHOCK_ABSORBER_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.SHOCK_ABSORBER_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' MAX SPEED.......250/.55', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L/G..........KEEP DOWN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}




A333_ewd_msg.BRAKES_HOT = newEWDwarningMessage('BRAKES_HOT', 'BRAKES$1', 'BRAKES', 'HOT', 1, 0, 1, 0, 1, 2, 2, 11, 2, 6600)
A333_ewd_msg.BRAKES_HOT.Inhibit = {0,0,0,1,0,0,0,1,0,0}
A333_ewd_msg.BRAKES_HOT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.BRAKES_HOT.MsgLine = {
	{MsgColor = 3, MsgText = '   .IF PERF PERMITS :   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L/G........DN FOR COOL', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BRK FAN.............ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -DELAY T.O. FOR COOL   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED.......250/.60', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}



A333_ewd_msg.BRAKES_ANTI_SKID_NWS_OFF = newEWDwarningMessage('BRAKES_ANTI_SKID_NWS_OFF', 'BRAKES$1', 'BRAKES', 'ANTI SKID/NWS OFF', 1, 0, 1, 0, 1, 2, 2, 11, 2, 6610)
A333_ewd_msg.BRAKES_ANTI_SKID_NWS_OFF.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.BRAKES_ANTI_SKID_NWS_OFF.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.BRAKES_ANTI_SKID_NWS_OFF.MsgLine = {
	{MsgColor = 4, MsgText = ' MAX BRK PR......1000 PSI', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}



-- A320 THR LK (A333.autopilot, see A333.ecam_fws200)
A333_ewd_msg.ENG_THRUST_LOCKED = newEWDwarningMessage('ENG_THRUST_LOCKED', 'ENG$1', 'ENG', 'THRUST LOCKED', 1, 0, 1, 0, 1, 2, 2, 0, 2, 4497)
A333_ewd_msg.ENG_THRUST_LOCKED.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_THRUST_LOCKED.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ENG_THRUST_LOCKED.MsgLine = {
	{MsgColor = 4, MsgText = ' -THR LEVERS.........MOVE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

-- A320 take-off securing (MCDU take-off data)
A333_ewd_msg.TO_SPEEDS_NOT_INSERTED = newEWDwarningMessage('TO_SPEEDS_NOT_INSERTED', 'T.O$1', 'T.O', 'SPEEDS NOT INSERTED', 1, 0, 1, 0, 1, 2, 2, 0, 2, 1360)
A333_ewd_msg.TO_SPEEDS_NOT_INSERTED.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.TO_SPEEDS_NOT_INSERTED.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.TO_SPEEDS_NOT_INSERTED.MsgLine = {}

A333_ewd_msg.TO_V1_VR_V2_DISAGREE = newEWDwarningMessage('TO_V1_VR_V2_DISAGREE', 'T.O$2', 'T.O', 'V1/VR/V2 DISAGREE', 1, 0, 1, 0, 1, 2, 2, 0, 2, 1361)
A333_ewd_msg.TO_V1_VR_V2_DISAGREE.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.TO_V1_VR_V2_DISAGREE.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.TO_V1_VR_V2_DISAGREE.MsgLine = {}

A333_ewd_msg.TO_SPEEDS_TOO_LOW = newEWDwarningMessage('TO_SPEEDS_TOO_LOW', 'T.O$3', 'T.O', 'SPEEDS TOO LOW', 1, 0, 1, 0, 1, 2, 2, 0, 2, 1362)
A333_ewd_msg.TO_SPEEDS_TOO_LOW.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.TO_SPEEDS_TOO_LOW.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.TO_SPEEDS_TOO_LOW.MsgLine = {
	{MsgColor = 4, MsgText = ' -TOW AND T.O DATA..CHECK', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.FCTL_FLAP_MCDU_DISAGREE = newEWDwarningMessage('FCTL_FLAP_MCDU_DISAGREE', 'F/CTL$9', 'F/CTL', 'FLAP/MCDU DISAGREE', 1, 0, 1, 0, 1, 2, 2, 12, 2, 1363)
A333_ewd_msg.FCTL_FLAP_MCDU_DISAGREE.Inhibit = {0,0,0,0,1,1,1,1,0,0}
A333_ewd_msg.FCTL_FLAP_MCDU_DISAGREE.CmdInputs = ':CLR:RCL:EC:'
A333_ewd_msg.FCTL_FLAP_MCDU_DISAGREE.MsgLine = {}

A333_ewd_msg.AUTO_FLT_ATHR_OFF = newEWDwarningMessage('AUTO_FLT_ATHR_OFF', 'AUTO FLT$1', 'AUTO FLT', 'A/THR OFF', 1, 0, 1, 0, 1, 2, 2, 0, 2, 4496)
A333_ewd_msg.AUTO_FLT_ATHR_OFF.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AUTO_FLT_ATHR_OFF.CmdInputs = ':CLR:RCL:C:EC:'

-- A320 GPWS panel (A333.gpws, see A333.ecam_fws200)
A333_ewd_msg.NAV_GPWS_FAULT = newEWDwarningMessage('NAV_GPWS_FAULT', 'NAV$1', 'NAV', 'GPWS FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5270)
A333_ewd_msg.NAV_GPWS_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_GPWS_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_GPWS_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -GPWS SYS............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_GPWS_TERR_DET_FAULT = newEWDwarningMessage('NAV_GPWS_TERR_DET_FAULT', 'NAV$1', 'NAV', 'GPWS TERR DET FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5275)
A333_ewd_msg.NAV_GPWS_TERR_DET_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_GPWS_TERR_DET_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_GPWS_TERR_DET_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -GPWS TERR...........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

-- A320 ELEC (A333.elec, see A333.ecam_fws200)
A333_ewd_msg.ELEC_IDG_1_OIL_OVHT = newEWDwarningMessage('ELEC_IDG_1_OIL_OVHT', 'ELEC$1', 'ELEC', 'IDG 1 OIL OVHT', 1, 0, 1, 0, 1, 2, 2, 6, 2, 4250)
A333_ewd_msg.ELEC_IDG_1_OIL_OVHT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.ELEC_IDG_1_OIL_OVHT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ELEC_IDG_1_OIL_OVHT.MsgLine = {
	{MsgColor = 4, MsgText = ' -IDG 1..............DISC', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ELEC_IDG_2_OIL_OVHT = newEWDwarningMessage('ELEC_IDG_2_OIL_OVHT', 'ELEC$1', 'ELEC', 'IDG 2 OIL OVHT', 1, 0, 1, 0, 1, 2, 2, 6, 2, 4255)
A333_ewd_msg.ELEC_IDG_2_OIL_OVHT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.ELEC_IDG_2_OIL_OVHT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ELEC_IDG_2_OIL_OVHT.MsgLine = {
	{MsgColor = 4, MsgText = ' -IDG 2..............DISC', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ELEC_GEN_1_FAULT = newEWDwarningMessage('ELEC_GEN_1_FAULT', 'ELEC$1', 'ELEC', 'GEN 1 FAULT', 1, 0, 1, 0, 1, 2, 2, 6, 2, 4260)
A333_ewd_msg.ELEC_GEN_1_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.ELEC_GEN_1_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ELEC_GEN_1_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -GEN 1.......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '   .IF UNSUCCESSFUL :   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -GEN 1...............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ELEC_APU_GEN_FAULT = newEWDwarningMessage('ELEC_APU_GEN_FAULT', 'ELEC$1', 'ELEC', 'APU GEN FAULT', 1, 0, 1, 0, 1, 2, 2, 6, 2, 4268)
A333_ewd_msg.ELEC_APU_GEN_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.ELEC_APU_GEN_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ELEC_APU_GEN_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -APU GEN.....OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '   .IF UNSUCCESSFUL :   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -APU GEN.............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.ELEC_GEN_2_FAULT = newEWDwarningMessage('ELEC_GEN_2_FAULT', 'ELEC$1', 'ELEC', 'GEN 2 FAULT', 1, 0, 1, 0, 1, 2, 2, 6, 2, 4265)
A333_ewd_msg.ELEC_GEN_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.ELEC_GEN_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.ELEC_GEN_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -GEN 2.......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = '   .IF UNSUCCESSFUL :   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -GEN 2...............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

-- A320 hydraulic reservoirs (A333.systems, see A333.ecam_fws200)
A333_ewd_msg.HYD_G_RSVR_LO_AIR_PR = newEWDwarningMessage('HYD_G_RSVR_LO_AIR_PR', 'HYD$1', 'HYD', 'G RSVR LO AIR PR', 1, 0, 1, 0, 1, 2, 2, 6, 2, 5300)
A333_ewd_msg.HYD_G_RSVR_LO_AIR_PR.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.HYD_G_RSVR_LO_AIR_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_G_RSVR_LO_AIR_PR.MsgLine = {
	{MsgColor = 3, MsgText = ' .IF PRESS FLUCTUATES :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -GREEN ENG 1 PUMP...OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.HYD_G_RSVR_OVHT = newEWDwarningMessage('HYD_G_RSVR_OVHT', 'HYD$1', 'HYD', 'G RSVR OVHT', 1, 0, 1, 0, 1, 2, 2, 6, 2, 5305)
A333_ewd_msg.HYD_G_RSVR_OVHT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.HYD_G_RSVR_OVHT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_G_RSVR_OVHT.MsgLine = {
	{MsgColor = 4, MsgText = ' -GREEN ENG 1 PUMP...OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.HYD_B_RSVR_LO_AIR_PR = newEWDwarningMessage('HYD_B_RSVR_LO_AIR_PR', 'HYD$1', 'HYD', 'B RSVR LO AIR PR', 1, 0, 1, 0, 1, 2, 2, 6, 2, 5310)
A333_ewd_msg.HYD_B_RSVR_LO_AIR_PR.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.HYD_B_RSVR_LO_AIR_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_B_RSVR_LO_AIR_PR.MsgLine = {
	{MsgColor = 3, MsgText = ' .IF PRESS FLUCTUATES :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -BLUE ELEC PUMP.....OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.HYD_B_RSVR_OVHT = newEWDwarningMessage('HYD_B_RSVR_OVHT', 'HYD$1', 'HYD', 'B RSVR OVHT', 1, 0, 1, 0, 1, 2, 2, 6, 2, 5315)
A333_ewd_msg.HYD_B_RSVR_OVHT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.HYD_B_RSVR_OVHT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_B_RSVR_OVHT.MsgLine = {
	{MsgColor = 4, MsgText = ' -BLUE ELEC PUMP.....OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.HYD_Y_RSVR_LO_AIR_PR = newEWDwarningMessage('HYD_Y_RSVR_LO_AIR_PR', 'HYD$1', 'HYD', 'Y RSVR LO AIR PR', 1, 0, 1, 0, 1, 2, 2, 6, 2, 5320)
A333_ewd_msg.HYD_Y_RSVR_LO_AIR_PR.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.HYD_Y_RSVR_LO_AIR_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_Y_RSVR_LO_AIR_PR.MsgLine = {
	{MsgColor = 3, MsgText = ' .IF PRESS FLUCTUATES :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -YELLOW ENG 2 PUMP..OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -YELLOW ELEC PUMP...OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.HYD_Y_RSVR_OVHT = newEWDwarningMessage('HYD_Y_RSVR_OVHT', 'HYD$1', 'HYD', 'Y RSVR OVHT', 1, 0, 1, 0, 1, 2, 2, 6, 2, 5325)
A333_ewd_msg.HYD_Y_RSVR_OVHT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.HYD_Y_RSVR_OVHT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.HYD_Y_RSVR_OVHT.MsgLine = {
	{MsgColor = 4, MsgText = ' -YELLOW ENG 2 PUMP..OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -YELLOW ELEC PUMP...OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

-- A320 ADIRS (inputs: A333.adirs, see A333.ecam_fws200)
A333_ewd_msg.NAV_ADR_1_FAULT = newEWDwarningMessage('NAV_ADR_1_FAULT', 'NAV$1', 'NAV', 'ADR 1 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5200)
A333_ewd_msg.NAV_ADR_1_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_ADR_1_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_ADR_1_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG...CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 1 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_ADR_2_FAULT = newEWDwarningMessage('NAV_ADR_2_FAULT', 'NAV$1', 'NAV', 'ADR 2 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5205)
A333_ewd_msg.NAV_ADR_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_ADR_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_ADR_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG....F/O 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 2 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_ADR_3_FAULT = newEWDwarningMessage('NAV_ADR_3_FAULT', 'NAV$1', 'NAV', 'ADR 3 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5210)
A333_ewd_msg.NAV_ADR_3_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_ADR_3_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_ADR_3_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ADR 3 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_ADR_1_2_FAULT = newEWDwarningMessage('NAV_ADR_1_2_FAULT', 'NAV$1', 'NAV', 'ADR 1+2 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5215)
A333_ewd_msg.NAV_ADR_1_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_ADR_1_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_ADR_1_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG...CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 1 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 2 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_ADR_1_3_FAULT = newEWDwarningMessage('NAV_ADR_1_3_FAULT', 'NAV$1', 'NAV', 'ADR 1+3 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5220)
A333_ewd_msg.NAV_ADR_1_3_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_ADR_1_3_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_ADR_1_3_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG....F/O 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 1 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 3 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_ADR_2_3_FAULT = newEWDwarningMessage('NAV_ADR_2_3_FAULT', 'NAV$1', 'NAV', 'ADR 2+3 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5225)
A333_ewd_msg.NAV_ADR_2_3_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_ADR_2_3_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_ADR_2_3_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG...CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 2 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 3 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_ADR_1_2_3_FAULT = newEWDwarningMessage('NAV_ADR_1_2_3_FAULT', 'NAV$1', 'NAV', 'ADR 1+2+3 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5230)
A333_ewd_msg.NAV_ADR_1_2_3_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_ADR_1_2_3_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_ADR_1_2_3_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -STBY INST..........USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 1 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 2 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ADR 3 P/B..........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_IR_1_FAULT = newEWDwarningMessage('NAV_IR_1_FAULT', 'NAV$1', 'NAV', 'IR 1 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5235)
A333_ewd_msg.NAV_IR_1_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_IR_1_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_IR_1_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ATT HDG SWTG....CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_IR_2_FAULT = newEWDwarningMessage('NAV_IR_2_FAULT', 'NAV$1', 'NAV', 'IR 2 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5240)
A333_ewd_msg.NAV_IR_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_IR_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_IR_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ATT HDG SWTG.....F/O 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_IR_3_FAULT = newEWDwarningMessage('NAV_IR_3_FAULT', 'NAV$1', 'NAV', 'IR 3 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5245)
A333_ewd_msg.NAV_IR_3_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_IR_3_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_IR_3_FAULT.MsgLine = {
}

A333_ewd_msg.NAV_IR_1_2_FAULT = newEWDwarningMessage('NAV_IR_1_2_FAULT', 'NAV$1', 'NAV', 'IR 1+2 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5250)
A333_ewd_msg.NAV_IR_1_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_IR_1_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_IR_1_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ATT HDG SWTG....CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -STBY INST..........USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_IR_1_3_FAULT = newEWDwarningMessage('NAV_IR_1_3_FAULT', 'NAV$1', 'NAV', 'IR 1+3 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5255)
A333_ewd_msg.NAV_IR_1_3_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_IR_1_3_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_IR_1_3_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ATT HDG SWTG.....F/O 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -STBY INST..........USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.NAV_IR_2_3_FAULT = newEWDwarningMessage('NAV_IR_2_3_FAULT', 'NAV$1', 'NAV', 'IR 2+3 FAULT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 5260)
A333_ewd_msg.NAV_IR_2_3_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.NAV_IR_2_3_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.NAV_IR_2_3_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ATT HDG SWTG....CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -STBY INST..........USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.IRS_IN_ALIGN_GT7 = newEWDwarningMessage('IRS_IN_ALIGN_GT7', 'MEM0$0', 'IRS IN ALIGN > 7 MN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7930)
A333_ewd_msg.IRS_IN_ALIGN_GT7.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_GT7.CmdInputs = ''

A333_ewd_msg.IRS_IN_ALIGN_7 = newEWDwarningMessage('IRS_IN_ALIGN_7', 'MEM0$0', 'IRS IN ALIGN 7 MN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7931)
A333_ewd_msg.IRS_IN_ALIGN_7.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_7.CmdInputs = ''

A333_ewd_msg.IRS_IN_ALIGN_6 = newEWDwarningMessage('IRS_IN_ALIGN_6', 'MEM0$0', 'IRS IN ALIGN 6 MN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7932)
A333_ewd_msg.IRS_IN_ALIGN_6.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_6.CmdInputs = ''

A333_ewd_msg.IRS_IN_ALIGN_5 = newEWDwarningMessage('IRS_IN_ALIGN_5', 'MEM0$0', 'IRS IN ALIGN 5 MN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7933)
A333_ewd_msg.IRS_IN_ALIGN_5.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_5.CmdInputs = ''

A333_ewd_msg.IRS_IN_ALIGN_4 = newEWDwarningMessage('IRS_IN_ALIGN_4', 'MEM0$0', 'IRS IN ALIGN 4 MN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7934)
A333_ewd_msg.IRS_IN_ALIGN_4.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_4.CmdInputs = ''

A333_ewd_msg.IRS_IN_ALIGN_3 = newEWDwarningMessage('IRS_IN_ALIGN_3', 'MEM0$0', 'IRS IN ALIGN 3 MN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7935)
A333_ewd_msg.IRS_IN_ALIGN_3.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_3.CmdInputs = ''

A333_ewd_msg.IRS_IN_ALIGN_2 = newEWDwarningMessage('IRS_IN_ALIGN_2', 'MEM0$0', 'IRS IN ALIGN 2 MN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7936)
A333_ewd_msg.IRS_IN_ALIGN_2.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_2.CmdInputs = ''

A333_ewd_msg.IRS_IN_ALIGN_1 = newEWDwarningMessage('IRS_IN_ALIGN_1', 'MEM0$0', 'IRS IN ALIGN 1 MN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7937)
A333_ewd_msg.IRS_IN_ALIGN_1.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_1.CmdInputs = ''

-- alignment time over, waiting for the present position (MCDU INIT FROM/TO)
A333_ewd_msg.IRS_IN_ALIGN_0 = newEWDwarningMessage('IRS_IN_ALIGN_0', 'MEM0$0', 'IRS IN ALIGN', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7938)
A333_ewd_msg.IRS_IN_ALIGN_0.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IRS_IN_ALIGN_0.CmdInputs = ''


-- A320 flight control computers and control laws (inputs: A333.fctl, see A333.ecam_fws200)
A333_ewd_msg.F_CTL_DIRECT_LAW = newEWDwarningMessage('F_CTL_DIRECT_LAW', 'F/CTL$1', 'F/CTL', 'DIRECT LAW', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5100)
A333_ewd_msg.F_CTL_DIRECT_LAW.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.F_CTL_DIRECT_LAW.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_DIRECT_LAW.MsgLine = {
	{MsgColor = 3, MsgText = ' (PROT LOST)', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED.......320/.77', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -MAN PITCH TRIM.....USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MANEUVER WITH CARE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' USE SPD BRK WITH CARE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_ALTN_LAW = newEWDwarningMessage('F_CTL_ALTN_LAW', 'F/CTL$1', 'F/CTL', 'ALTN LAW', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5110)
A333_ewd_msg.F_CTL_ALTN_LAW.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.F_CTL_ALTN_LAW.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_ALTN_LAW.MsgLine = {
	{MsgColor = 3, MsgText = ' (PROT LOST)', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX SPEED.......320/.77', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_FAC_1_2_FAULT = newEWDwarningMessage('F_CTL_FAC_1_2_FAULT', 'F/CTL$1', 'F/CTL', 'FAC 1+2 FAULT', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5120)
A333_ewd_msg.F_CTL_FAC_1_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.F_CTL_FAC_1_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_FAC_1_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -FAC 1+2....OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF UNSUCCESSFUL :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FAC 1+2............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' RUD WITH CARE ABV 160KT', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_ELAC_1_FAULT = newEWDwarningMessage('F_CTL_ELAC_1_FAULT', 'F/CTL$1', 'F/CTL', 'ELAC 1 FAULT', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5130)
A333_ewd_msg.F_CTL_ELAC_1_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.F_CTL_ELAC_1_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_ELAC_1_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ELAC 1.....OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF UNSUCCESSFUL :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ELAC 1.............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_ELAC_2_FAULT = newEWDwarningMessage('F_CTL_ELAC_2_FAULT', 'F/CTL$1', 'F/CTL', 'ELAC 2 FAULT', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5135)
A333_ewd_msg.F_CTL_ELAC_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.F_CTL_ELAC_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_ELAC_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -ELAC 2.....OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF UNSUCCESSFUL :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -ELAC 2.............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_SEC_1_FAULT = newEWDwarningMessage('F_CTL_SEC_1_FAULT', 'F/CTL$1', 'F/CTL', 'SEC 1 FAULT', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5140)
A333_ewd_msg.F_CTL_SEC_1_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.F_CTL_SEC_1_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_SEC_1_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -SEC 1......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF UNSUCCESSFUL :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -SEC 1..............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' SPD BRK......DO NOT USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_SEC_2_FAULT = newEWDwarningMessage('F_CTL_SEC_2_FAULT', 'F/CTL$1', 'F/CTL', 'SEC 2 FAULT', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5145)
A333_ewd_msg.F_CTL_SEC_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.F_CTL_SEC_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_SEC_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -SEC 2......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF UNSUCCESSFUL :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -SEC 2..............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_SEC_3_FAULT = newEWDwarningMessage('F_CTL_SEC_3_FAULT', 'F/CTL$1', 'F/CTL', 'SEC 3 FAULT', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5150)
A333_ewd_msg.F_CTL_SEC_3_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.F_CTL_SEC_3_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_SEC_3_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -SEC 3......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF UNSUCCESSFUL :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -SEC 3..............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' SPD BRK......DO NOT USE', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_FAC_1_FAULT = newEWDwarningMessage('F_CTL_FAC_1_FAULT', 'F/CTL$1', 'F/CTL', 'FAC 1 FAULT', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5160)
A333_ewd_msg.F_CTL_FAC_1_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.F_CTL_FAC_1_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_FAC_1_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -FAC 1......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF UNSUCCESSFUL :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FAC 1..............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.F_CTL_FAC_2_FAULT = newEWDwarningMessage('F_CTL_FAC_2_FAULT', 'F/CTL$1', 'F/CTL', 'FAC 2 FAULT', 1, 0, 1, 0, 1, 2, 2, 12, 2, 5165)
A333_ewd_msg.F_CTL_FAC_2_FAULT.Inhibit = {0,0,0,1,1,0,0,1,0,0}
A333_ewd_msg.F_CTL_FAC_2_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.F_CTL_FAC_2_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -FAC 2......OFF THEN ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 3, MsgText = ' .IF UNSUCCESSFUL :', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FAC 2..............OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}




A333_ewd_msg.L_R_WING_TK_LO_LVL = newEWDwarningMessage('L_R_WING_TK_LO_LVL', 'FUEL$1', 'FUEL', 'L+R WING TK LO LVL', 1, 0, 1, 0, 1, 2, 2, 13, 2, 6700)
A333_ewd_msg.L_R_WING_TK_LO_LVL.Inhibit = {0,0,1,1,1,0,1,1,1,0}
A333_ewd_msg.L_R_WING_TK_LO_LVL.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.L_R_WING_TK_LO_LVL.MsgLine = {
	{MsgColor = 4, MsgText = ' -L TK PUMP 1........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L TK PUMP 2........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -R TK PUMP 1........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -R TK PUMP 2........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FUEL X FEED.........ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.L_WING_TK_LO_LVL = newEWDwarningMessage('L_WING_TK_LO_LVL', 'FUEL$1', 'FUEL', 'L WING TK LO LVL', 1, 0, 1, 0, 1, 2, 2, 13, 2, 6710)
A333_ewd_msg.L_WING_TK_LO_LVL.Inhibit = {0,0,1,1,1,0,1,1,1,0}
A333_ewd_msg.L_WING_TK_LO_LVL.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.L_WING_TK_LO_LVL.MsgLine = {
	{MsgColor = 3, MsgText = '  .IF FUEL UNBALANCE:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FUEL X FEED.........ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L TK PUMP 1........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -L TK PUMP 2........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.R_WING_TK_LO_LVL = newEWDwarningMessage('R_WING_TK_LO_LVL', 'FUEL$1', 'FUEL', 'R WING TK LO LVL', 1, 0, 1, 0, 1, 2, 2, 13, 2, 6720)
A333_ewd_msg.R_WING_TK_LO_LVL.Inhibit = {0,0,1,1,1,0,1,1,1,0}
A333_ewd_msg.R_WING_TK_LO_LVL.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.R_WING_TK_LO_LVL.MsgLine = {
	{MsgColor = 3, MsgText = '  .IF FUEL UNBALANCE:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -FUEL X FEED.........ON', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -R TK PUMP 1........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -R TK PUMP 2........OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}








A333_ewd_msg.X_BLEED_FAULT = newEWDwarningMessage('X_BLEED_FAULT', 'AIR$1', 'AIR', 'X BLEED FAULT', 1, 0, 1, 0, 1, 2, 2, 2, 2, 6800)
A333_ewd_msg.X_BLEED_FAULT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.X_BLEED_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.X_BLEED_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -X BLEED........MAN CTL', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -WING ANTI ICE......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AVOID ICING CONDITIONS', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}






A333_ewd_msg.AI_ENG1_VALVE_CLOSED = newEWDwarningMessage('AI_ENG1_VALVE_CLOSED', 'ANTI ICE$2', 'ANTI ICE', 'ENG 1 VALVE CLSD', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6850)
A333_ewd_msg.AI_ENG1_VALVE_CLOSED.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_ENG1_VALVE_CLOSED.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_ENG1_VALVE_CLOSED.MsgLine = {
	{MsgColor = 4, MsgText = ' AVOID ICING CONDITIONS ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}



A333_ewd_msg.AI_ENG2_VALVE_CLOSED = newEWDwarningMessage('AI_ENG2_VALVE_CLOSED', 'ANTI ICE$2', 'ANTI ICE', 'ENG 2 VALVE CLSD', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6852)
A333_ewd_msg.AI_ENG2_VALVE_CLOSED.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_ENG2_VALVE_CLOSED.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_ENG2_VALVE_CLOSED.MsgLine = {
	{MsgColor = 4, MsgText = ' AVOID ICING CONDITIONS ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}






-- A320 ANTI ICE (A333.antiice, see A333.ecam_fws200)
A333_ewd_msg.AI_ENG1_VALVE_OPEN = newEWDwarningMessage('AI_ENG1_VALVE_OPEN', 'ANTI ICE$2', 'ANTI ICE', 'ENG 1 VALVE OPEN', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6853)
A333_ewd_msg.AI_ENG1_VALVE_OPEN.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_ENG1_VALVE_OPEN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_ENG1_VALVE_OPEN.MsgLine = {
}

A333_ewd_msg.AI_ENG2_VALVE_OPEN = newEWDwarningMessage('AI_ENG2_VALVE_OPEN', 'ANTI ICE$2', 'ANTI ICE', 'ENG 2 VALVE OPEN', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6854)
A333_ewd_msg.AI_ENG2_VALVE_OPEN.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_ENG2_VALVE_OPEN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_ENG2_VALVE_OPEN.MsgLine = {
}

A333_ewd_msg.AI_L_WING_LO_PR = newEWDwarningMessage('AI_L_WING_LO_PR', 'ANTI ICE$2', 'ANTI ICE', 'L WING LO PR', 1, 0, 1, 0, 1, 2, 2, 2, 2, 6860)
A333_ewd_msg.AI_L_WING_LO_PR.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_L_WING_LO_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_L_WING_LO_PR.MsgLine = {
	{MsgColor = 4, MsgText = ' -X BLEED...........OPEN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_R_WING_LO_PR = newEWDwarningMessage('AI_R_WING_LO_PR', 'ANTI ICE$2', 'ANTI ICE', 'R WING LO PR', 1, 0, 1, 0, 1, 2, 2, 2, 2, 6861)
A333_ewd_msg.AI_R_WING_LO_PR.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_R_WING_LO_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_R_WING_LO_PR.MsgLine = {
	{MsgColor = 4, MsgText = ' -X BLEED...........OPEN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_LR_WING_LO_PR = newEWDwarningMessage('AI_LR_WING_LO_PR', 'ANTI ICE$2', 'ANTI ICE', 'L+R WING LO PR', 1, 0, 1, 0, 1, 2, 2, 2, 2, 6862)
A333_ewd_msg.AI_LR_WING_LO_PR.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_LR_WING_LO_PR.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_LR_WING_LO_PR.MsgLine = {
	{MsgColor = 4, MsgText = ' -WING ANTI ICE......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' AVOID ICING CONDITIONS ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_CAPT_PITOT = newEWDwarningMessage('AI_CAPT_PITOT', 'ANTI ICE$2', 'ANTI ICE', 'CAPT PITOT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6870)
A333_ewd_msg.AI_CAPT_PITOT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_CAPT_PITOT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_CAPT_PITOT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG...CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_FO_PITOT = newEWDwarningMessage('AI_FO_PITOT', 'ANTI ICE$2', 'ANTI ICE', 'F/O PITOT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6871)
A333_ewd_msg.AI_FO_PITOT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_FO_PITOT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_FO_PITOT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG....F/O 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_STBY_PITOT = newEWDwarningMessage('AI_STBY_PITOT', 'ANTI ICE$2', 'ANTI ICE', 'STBY PITOT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6872)
A333_ewd_msg.AI_STBY_PITOT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_STBY_PITOT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_STBY_PITOT.MsgLine = {
}

A333_ewd_msg.AI_CAPT_L_STAT = newEWDwarningMessage('AI_CAPT_L_STAT', 'ANTI ICE$2', 'ANTI ICE', 'CAPT L STAT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6873)
A333_ewd_msg.AI_CAPT_L_STAT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_CAPT_L_STAT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_CAPT_L_STAT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG...CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_CAPT_R_STAT = newEWDwarningMessage('AI_CAPT_R_STAT', 'ANTI ICE$2', 'ANTI ICE', 'CAPT R STAT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6874)
A333_ewd_msg.AI_CAPT_R_STAT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_CAPT_R_STAT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_CAPT_R_STAT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG...CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_FO_L_STAT = newEWDwarningMessage('AI_FO_L_STAT', 'ANTI ICE$2', 'ANTI ICE', 'F/O L STAT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6875)
A333_ewd_msg.AI_FO_L_STAT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_FO_L_STAT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_FO_L_STAT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG....F/O 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_FO_R_STAT = newEWDwarningMessage('AI_FO_R_STAT', 'ANTI ICE$2', 'ANTI ICE', 'F/O R STAT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6876)
A333_ewd_msg.AI_FO_R_STAT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_FO_R_STAT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_FO_R_STAT.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG....F/O 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_STBY_L_STAT = newEWDwarningMessage('AI_STBY_L_STAT', 'ANTI ICE$2', 'ANTI ICE', 'STBY L STAT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6877)
A333_ewd_msg.AI_STBY_L_STAT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_STBY_L_STAT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_STBY_L_STAT.MsgLine = {
}

A333_ewd_msg.AI_STBY_R_STAT = newEWDwarningMessage('AI_STBY_R_STAT', 'ANTI ICE$2', 'ANTI ICE', 'STBY R STAT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6878)
A333_ewd_msg.AI_STBY_R_STAT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_STBY_R_STAT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_STBY_R_STAT.MsgLine = {
}

A333_ewd_msg.AI_CAPT_AOA = newEWDwarningMessage('AI_CAPT_AOA', 'ANTI ICE$2', 'ANTI ICE', 'CAPT AOA', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6879)
A333_ewd_msg.AI_CAPT_AOA.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_CAPT_AOA.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_CAPT_AOA.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG...CAPT 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_FO_AOA = newEWDwarningMessage('AI_FO_AOA', 'ANTI ICE$2', 'ANTI ICE', 'F/O AOA', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6880)
A333_ewd_msg.AI_FO_AOA.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_FO_AOA.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_FO_AOA.MsgLine = {
	{MsgColor = 4, MsgText = ' -AIR DATA SWTG....F/O 3', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}

A333_ewd_msg.AI_STBY_AOA = newEWDwarningMessage('AI_STBY_AOA', 'ANTI ICE$2', 'ANTI ICE', 'STBY AOA', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6881)
A333_ewd_msg.AI_STBY_AOA.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_STBY_AOA.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_STBY_AOA.MsgLine = {
}

A333_ewd_msg.AI_CAPT_TAT = newEWDwarningMessage('AI_CAPT_TAT', 'ANTI ICE$2', 'ANTI ICE', 'CAPT TAT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6882)
A333_ewd_msg.AI_CAPT_TAT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_CAPT_TAT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_CAPT_TAT.MsgLine = {
}

A333_ewd_msg.AI_FO_TAT = newEWDwarningMessage('AI_FO_TAT', 'ANTI ICE$2', 'ANTI ICE', 'F/O TAT', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6883)
A333_ewd_msg.AI_FO_TAT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_FO_TAT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_FO_TAT.MsgLine = {
}

A333_ewd_msg.AI_L_WINDSHIELD = newEWDwarningMessage('AI_L_WINDSHIELD', 'ANTI ICE$2', 'ANTI ICE', 'L WINDSHIELD', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6884)
A333_ewd_msg.AI_L_WINDSHIELD.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_L_WINDSHIELD.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_L_WINDSHIELD.MsgLine = {
}

A333_ewd_msg.AI_R_WINDSHIELD = newEWDwarningMessage('AI_R_WINDSHIELD', 'ANTI ICE$2', 'ANTI ICE', 'R WINDSHIELD', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6885)
A333_ewd_msg.AI_R_WINDSHIELD.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_R_WINDSHIELD.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_R_WINDSHIELD.MsgLine = {
}

A333_ewd_msg.AI_L_WINDOW = newEWDwarningMessage('AI_L_WINDOW', 'ANTI ICE$2', 'ANTI ICE', 'L WINDOW', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6886)
A333_ewd_msg.AI_L_WINDOW.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_L_WINDOW.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_L_WINDOW.MsgLine = {
}

A333_ewd_msg.AI_R_WINDOW = newEWDwarningMessage('AI_R_WINDOW', 'ANTI ICE$2', 'ANTI ICE', 'R WINDOW', 1, 0, 1, 0, 1, 2, 2, 0, 2, 6887)
A333_ewd_msg.AI_R_WINDOW.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.AI_R_WINDOW.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.AI_R_WINDOW.MsgLine = {
}

-- A330 (not on the A320: AI_*_WING_LO_PR)
A333_ewd_msg.WING_ANTI_ICE_SYS_FAULT = newEWDwarningMessage('WING_ANTI_ICE_SYS_FAULT', 'WING A.ICE$1', 'WING A.ICE', 'SYS FAULT', 1, 0, 1, 0, 1, 2, 2, 2, 2, 6900)
A333_ewd_msg.WING_ANTI_ICE_SYS_FAULT.Inhibit = {0,0,1,1,1,0,1,1,0,0}
A333_ewd_msg.WING_ANTI_ICE_SYS_FAULT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.WING_ANTI_ICE_SYS_FAULT.MsgLine = {
	{MsgColor = 4, MsgText = ' -X BLEED...........OPEN', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -WING ANTI ICE......OFF', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' -AVOID ICING CONDITIONS', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0}
}









A333_ewd_msg.DOOR_L_FWD_CABIN = newEWDwarningMessage('DOOR_L_FWD_CABIN', 'DOOR$1', 'DOOR', 'L FWD CABIN', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7000)
A333_ewd_msg.DOOR_L_FWD_CABIN.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_L_FWD_CABIN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_L_FWD_CABIN.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.DOOR_L_MID_CABIN = newEWDwarningMessage('DOOR_L_MID_CABIN', 'DOOR$1', 'DOOR', 'L MID CABIN', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7005)
A333_ewd_msg.DOOR_L_MID_CABIN.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_L_MID_CABIN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_L_MID_CABIN.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.DOOR_L_AFT_CABIN = newEWDwarningMessage('DOOR_L_AFT_CABIN', 'DOOR$1', 'DOOR', 'L AFT CABIN', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7010)
A333_ewd_msg.DOOR_L_AFT_CABIN.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_L_AFT_CABIN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_L_AFT_CABIN.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.DOOR_R_FWD_CABIN = newEWDwarningMessage('DOOR_R_FWD_CABIN', 'DOOR$1', 'DOOR', 'R FWD CABIN', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7015)
A333_ewd_msg.DOOR_R_FWD_CABIN.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_R_FWD_CABIN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_R_FWD_CABIN.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.DOOR_R_MID_CABIN = newEWDwarningMessage('DOOR_R_MID_CABIN', 'DOOR$1', 'DOOR', 'R MID CABIN', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7020)
A333_ewd_msg.DOOR_R_MID_CABIN.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_R_MID_CABIN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_R_MID_CABIN.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.DOOR_R_AFT_CABIN = newEWDwarningMessage('DOOR_R_AFT_CABIN', 'DOOR$1', 'DOOR', 'R AFT CABIN', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7025)
A333_ewd_msg.DOOR_R_AFT_CABIN.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_R_AFT_CABIN.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_R_AFT_CABIN.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.DOOR_L_EMER_EXIT = newEWDwarningMessage('DOOR_L_EMER_EXIT', 'DOOR$1', 'DOOR', 'L EMER EXIT', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7030)
A333_ewd_msg.DOOR_L_EMER_EXIT.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_L_EMER_EXIT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_L_EMER_EXIT.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.DOOR_R_EMER_EXIT = newEWDwarningMessage('DOOR_R_EMER_EXIT', 'DOOR$1', 'DOOR', 'R EMER EXIT', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7035)
A333_ewd_msg.DOOR_R_EMER_EXIT.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_R_EMER_EXIT.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_R_EMER_EXIT.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.DOOR_R_AVIONICS = newEWDwarningMessage('DOOR_R_AVIONICS', 'DOOR$1', 'DOOR', 'R AVIONICS', 1, 0, 1, 0, 1, 2, 2, 10, 2, 7040)
A333_ewd_msg.DOOR_R_AVIONICS.Inhibit = {1, 0, 0, 1, 1, 0, 1, 1, 0, 1}
A333_ewd_msg.DOOR_R_AVIONICS.CmdInputs = ':CLR:RCL:C:EC:'
A333_ewd_msg.DOOR_R_AVIONICS.MsgLine = {
	{MsgColor = 3, MsgText = '     .IF ABN CAB V/S:   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = ' MAX FL..........100/MEA', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}






-----| EWD ZONE 0 (LEFT) CONFIG MEMO

A333_ewd_msg.TO_MEMO = newEWDwarningMessage('TO_MEMO', 'TO_MEMO', 'T.O', '', 1, 0, 2, 0, 5, 0, 0, 0, 0, 7900)
A333_ewd_msg.TO_MEMO.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.TO_MEMO.CmdInputs = ''
A333_ewd_msg.TO_MEMO.MsgLine = {
	{MsgColor = 2, MsgText = '    AUTO BRK            ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '            .....MAX    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    AUTO BRK MAX        ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    SIGNS               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         .........ON    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    SIGNS ON            ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    CABIN               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         ......CHECK    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    CABIN READY         ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    SPLRS               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         ........ARM    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    SPLRS ARMED         ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    FLAPS               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         ........T.O    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    FLAPS T.O           ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    T.O CONFIG          ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '              ..TEST    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    T.O CONFIG NORMAL   ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}

A333_ewd_msg.LDG_MEMO = newEWDwarningMessage('LDG_MEMO', 'LDG_MEMO', 'LDG', '', 1, 0, 2, 0, 5, 0, 0, 0, 0, 7910)
A333_ewd_msg.LDG_MEMO.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.LDG_MEMO.CmdInputs = ''
A333_ewd_msg.LDG_MEMO.MsgLine = {
	{MsgColor = 2, MsgText = '    LDG GEAR            ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '            ......DN    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    LDG GEAR DN         ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    SIGNS               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         .........ON    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    SIGNS ON            ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    CABIN               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         ......CHECK    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    CABIN READY         ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    SPLRS               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         ........ARM    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    SPLRS ARMED         ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    FLAPS               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         .......FULL    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    FLAPS FULL          ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},

	{MsgColor = 2, MsgText = '    FLAPS               ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 4, MsgText = '         .....CONF 3    ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
	{MsgColor = 2, MsgText = '    FLAPS CONF 3        ', MsgVisible = 0, MsgCleared = 0, MsgStatus = 0},
}




-----| EWD ZONE 0 (LEFT) MEMO

A333_ewd_msg.GND_SPLRS_ARMED = newEWDwarningMessage('GND_SPLRS_ARMED', 'MEM0$1', 'GND SPLRS ARMED', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7950)
A333_ewd_msg.GND_SPLRS_ARMED.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.GND_SPLRS_ARMED.CmdInputs = ''

A333_ewd_msg.SEAT_BELTS = newEWDwarningMessage('SEAT_BELTS', 'MEM0$2', 'SEAT BELTS', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7955)
A333_ewd_msg.SEAT_BELTS.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.SEAT_BELTS.CmdInputs = ''

A333_ewd_msg.NO_SMOKING = newEWDwarningMessage('NO_SMOKING', 'MEM0$3', 'NO SMOKING', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7960)
A333_ewd_msg.NO_SMOKING.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.NO_SMOKING.CmdInputs = ''

A333_ewd_msg.STROBE_LT_OFF = newEWDwarningMessage('STROBE_LT_OFF', 'MEM0$4', 'STROBE LT OFF', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7965)
A333_ewd_msg.STROBE_LT_OFF.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.STROBE_LT_OFF.CmdInputs = ''

A333_ewd_msg.GPWS_FLAP_MODE_OFF = newEWDwarningMessage('GPWS_FLAP_MODE_OFF', 'MEM0$5', 'GPWS FLAP MODE OFF', '', 0, 0, 2, 0, 6, 0, 0, 0, 0, 7970)
A333_ewd_msg.GPWS_FLAP_MODE_OFF.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.GPWS_FLAP_MODE_OFF.CmdInputs = ''

















-----------------------------------    Z O N E  1    ------------------------------------

-----| EWD ZONE 1 (RIGHT) SPECIAL LINES

A333_ewd_msg.TO_INHIBIT = newEWDwarningMessage('TO_INHIBIT', 'SL1$1', 'T.O INHIBIT ', '', 0, 0, 5, 1, 0, 0, 0, 0, 0, 8010)
A333_ewd_msg.TO_INHIBIT.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.TO_INHIBIT.CmdInputs = ''

A333_ewd_msg.LDG_INHIBIT = newEWDwarningMessage('LDG_INHIBIT', 'SL1$2', 'LDG INHIBIT ', '', 0, 0, 5, 1, 0, 0, 0, 0, 0, 8020)
A333_ewd_msg.LDG_INHIBIT.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.LDG_INHIBIT.CmdInputs = ''

A333_ewd_msg.LAND_ASAP_RED = newEWDwarningMessage('LAND_ASAP_RED', 'SL1$3', 'LAND ASAP   ', '', 0, 0, 0, 1, 0, 0, 0, 0, 0, 8030)
A333_ewd_msg.LAND_ASAP_RED.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.LAND_ASAP_RED.CmdInputs = ''

A333_ewd_msg.LAND_ASAP_AMBER = newEWDwarningMessage('LAND_ASAP_AMBER', 'SL1$4', 'LAND ASAP   ', '', 0, 0, 1, 1, 0, 0, 0, 0, 0, 8040)
A333_ewd_msg.LAND_ASAP_AMBER.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.LAND_ASAP_AMBER.CmdInputs = ''

A333_ewd_msg.AP_OFF_TEXT = newEWDwarningMessage('AP_OFF_TEXT', '', 'AP OFF', '', 0, 0, 1, 1, 0, 0, 0, 0, 0, 8050)
A333_ewd_msg.AP_OFF_TEXT.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AP_OFF_TEXT.CmdInputs = ''

--name, itemGroup, itemTitle, warningTitle, itemGfx, warningGfx, titleColor, zone, failType, level, master, sysPage, aural, priority


-----| EWD ZONE 1 (RIGHT) SECONDARY FAILURES

A333_ewd_msg.AIR_BLEED = newEWDwarningMessage('AIR_BLEED', '*AIR BLEED$1', '_AIR BLEED  ', '', 0, 0, 1, 1, 4, 0, 0, 2, 0, 8500)
A333_ewd_msg.AIR_BLEED.Inhibit = {0,0,0,1,1,0,0,0,0,0}
A333_ewd_msg.AIR_BLEED.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.CAB_PRESS = newEWDwarningMessage('CAB_PRESS', '*CAB PRESS$1', '_CAB PRESS  ', '', 0, 0, 1, 1, 4, 0, 0, 2, 0, 8505)
A333_ewd_msg.CAB_PRESS.Inhibit = {0,0,0,1,1,0,0,0,0,0}
A333_ewd_msg.CAB_PRESS.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.AVNCS_VENT = newEWDwarningMessage('AVNCS_VENT', '*AVNCS_VENT$1', '_AVNCS VENT ', '', 0, 0, 1, 1, 4, 0, 0, 3, 0, 8510)
A333_ewd_msg.AVNCS_VENT.Inhibit = {0,0,0,1,1,0,0,0,1,1}
A333_ewd_msg.AVNCS_VENT.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.ELEC = newEWDwarningMessage('ELEC', '*ELEC$4', '_ELEC       ', '', 0, 0, 1, 1, 4, 0, 0, 4, 0, 8515)
A333_ewd_msg.ELEC.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ELEC.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.HYDB = newEWDwarningMessage('HYDB', '*HYD$3', '_HYD        ', '', 0, 0, 1, 1, 4, 0, 0, 6, 0, 8520)
A333_ewd_msg.HYDB.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.HYDB.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.HYDY = newEWDwarningMessage('HYDY', '*HYD$3', '_HYD        ', '', 0, 0, 1, 1, 4, 0, 0, 6, 0, 8525)
A333_ewd_msg.HYDY.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.HYDY.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.HYDG = newEWDwarningMessage('HYDG', '*HYD$3', '_HYD        ', '', 0, 0, 1, 1, 4, 0, 0, 6, 0, 8530)
A333_ewd_msg.HYDG.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.HYDG.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.FUEL = newEWDwarningMessage('FUEL', '*FUEL$4', '_FUEL       ', '', 0, 0, 1, 1, 4, 0, 0, 13, 0, 8535)
A333_ewd_msg.FUEL.Inhibit = {0,0,0,1,0,0,0,1,0,0}
A333_ewd_msg.FUEL.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.AIR_COND = newEWDwarningMessage('AIR_COND', '*AIR COND$1', '_AIR COND   ', '', 0, 0, 1, 1, 4, 0, 0, 2, 0, 8540)
A333_ewd_msg.AIR_COND.Inhibit = {0,0,0,1,0,0,0,1,0,0}
A333_ewd_msg.AIR_COND.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.BRAKES = newEWDwarningMessage('BRAKES', '*BRAKES$3', '_BRAKES     ', '', 0, 0, 1, 1, 4, 0, 0, 11, 0, 8545)
A333_ewd_msg.BRAKES.Inhibit = {0,0,0,1,0,0,0,1,0,0}
A333_ewd_msg.BRAKES.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.WHEEL = newEWDwarningMessage('WHEEL', '*WHEEL$2', '_WHEEL      ', '', 0, 0, 1, 1, 4, 0, 0, 11, 0, 8550)
A333_ewd_msg.WHEEL.Inhibit = {0,0,0,1,1,0,1,1,0,0}
A333_ewd_msg.WHEEL.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.FCTLG = newEWDwarningMessage('FCTLG', '*F/CTL$5', '_F/CTL      ', '', 0, 0, 1, 1, 4, 0, 0, 12, 0, 8555)
A333_ewd_msg.FCTLG.Inhibit = {0,0,0,1,1,0,1,1,0,0}
A333_ewd_msg.FCTLG.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.FCTLY = newEWDwarningMessage('FCTLY', '*F/CTL$5', '_F/CTL      ', '', 0, 0, 1, 1, 4, 0, 0, 12, 0, 8560)
A333_ewd_msg.FCTLY.Inhibit = {0,0,0,1,1,0,1,1,0,0}
A333_ewd_msg.FCTLY.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.FCTLB = newEWDwarningMessage('FCTLB', '*F/CTL$5', '_F/CTL      ', '', 0, 0, 1, 1, 4, 0, 0, 12, 0, 8565)
A333_ewd_msg.FCTLB.Inhibit = {0,0,0,1,1,0,1,1,0,0}
A333_ewd_msg.FCTLB.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.FCTLDC2 = newEWDwarningMessage('FCTLDC2', '*F/CTL$5', '_F/CTL      ', '', 0, 0, 1, 1, 4, 0, 0, 12, 0, 8570)
A333_ewd_msg.FCTLDC2.Inhibit = {0,0,0,1,0,0,0,1,0,0}
A333_ewd_msg.FCTLDC2.CmdInputs = ':CLR:RCL:'

A333_ewd_msg.FCTLESS = newEWDwarningMessage('FCTLESS', '*F/CTL$5', '_F/CTL      ', '', 0, 0, 1, 1, 4, 0, 0, 12, 0, 8575)
A333_ewd_msg.FCTLESS.Inhibit = {0,0,0,1,0,0,0,1,0,0}
A333_ewd_msg.FCTLESS.CmdInputs = ':CLR:RCL:'







-----| EWD ZONE 1 (RIGHT) MEMO

A333_ewd_msg.SPEED_BRAKE = newEWDwarningMessage('SPEED_BRAKE', 'MEM1$01', 'SPEED BRAKE ', '', 0, 0, 1, 1, 6, 0, 0, 0, 0, 9000)
A333_ewd_msg.SPEED_BRAKE.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.SPEED_BRAKE.CmdInputs = ''

A333_ewd_msg.PARK_BRAKE = newEWDwarningMessage('PARK_BRAKE', 'MEM1$02', 'PARK BRK    ', '', 0, 0, 1, 1, 6, 0, 0, 0, 0, 9010)
A333_ewd_msg.PARK_BRAKE.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.PARK_BRAKE.CmdInputs = ''

A333_ewd_msg.RAT_OUT = newEWDwarningMessage('RAT_OUT', 'MEM1$03', 'RAT OUT     ', '', 0, 0, 1, 1, 6, 0, 0, 0, 0, 9020)
A333_ewd_msg.RAT_OUT.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.RAT_OUT.CmdInputs = ''

A333_ewd_msg.RAM_AIR_ON = newEWDwarningMessage('RAM_AIR_ON', 'MEM1$04', 'RAM AIR ON  ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9030)
A333_ewd_msg.RAM_AIR_ON.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.RAM_AIR_ON.CmdInputs = ''

A333_ewd_msg.IGNITION = newEWDwarningMessage('IGNITION', 'MEM1$05', 'IGNITION    ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9040)
A333_ewd_msg.IGNITION.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.IGNITION.CmdInputs = ''

A333_ewd_msg.CABIN_READY = newEWDwarningMessage('CABIN_READY', 'MEM1$07', 'CABIN READY ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9060)
A333_ewd_msg.CABIN_READY.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.CABIN_READY.CmdInputs = ''

A333_ewd_msg.ENG_A_ICE = newEWDwarningMessage('ENG_A_ICE', 'MEM1$08', 'ENG A.ICE   ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9070)
A333_ewd_msg.ENG_A_ICE.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ENG_A_ICE.CmdInputs = ''

A333_ewd_msg.WING_A_ICE = newEWDwarningMessage('WING_A_ICE', 'MEM1$09', 'WING A.ICE  ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9080)
A333_ewd_msg.WING_A_ICE.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.WING_A_ICE.CmdInputs = ''

A333_ewd_msg.ICE_NOT_DET = newEWDwarningMessage('ICE_NOT_DET', 'MEM1$10', 'ICE NOT DET ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9090)
A333_ewd_msg.ICE_NOT_DET.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.ICE_NOT_DET.CmdInputs = ''

A333_ewd_msg.APU_AVAIL = newEWDwarningMessage('APU_AVAIL', 'MEM1$11', 'APU AVAIL   ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9100)
A333_ewd_msg.APU_AVAIL.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.APU_AVAIL.CmdInputs = ''

A333_ewd_msg.APU_BLEED = newEWDwarningMessage('APU_BLEED', 'MEM1$12', 'APU BLEED   ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9110)
A333_ewd_msg.APU_BLEED.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.APU_BLEED.CmdInputs = ''

A333_ewd_msg.BRK_FAN = newEWDwarningMessage('BRK_FAN', 'MEM1$13', 'BRK FAN     ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9120)
A333_ewd_msg.BRK_FAN.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.BRK_FAN.CmdInputs = ''

A333_ewd_msg.GPWS_FLAP_3 = newEWDwarningMessage('GPWS_FLAP_3', 'MEM1$14', 'GPWS FLAP 3 ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9130)
A333_ewd_msg.GPWS_FLAP_3.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.GPWS_FLAP_3.CmdInputs = ''

A333_ewd_msg.AUTO_BRK_LO = newEWDwarningMessage('AUTO_BRK_LO', 'MEM1$15', 'AUTO BRK LO ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9140)
A333_ewd_msg.AUTO_BRK_LO.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AUTO_BRK_LO.CmdInputs = ''

A333_ewd_msg.AUTO_BRK_MED = newEWDwarningMessage('AUTO_BRK_MED', 'MEM1$16', 'AUTO BRK MED', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9150)
A333_ewd_msg.AUTO_BRK_MED.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AUTO_BRK_MED.CmdInputs = ''

A333_ewd_msg.AUTO_BRK_MAX = newEWDwarningMessage('AUTO_BRK_MAX', 'MEM1$17', 'AUTO BRK MAX', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9160)
A333_ewd_msg.AUTO_BRK_MAX.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AUTO_BRK_MAX.CmdInputs = ''

A333_ewd_msg.AUTO_BRK_OFF = newEWDwarningMessage('AUTO_BRK_OFF', 'MEM1$18', 'AUTO BRK OFF', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9170)
A333_ewd_msg.AUTO_BRK_OFF.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.AUTO_BRK_OFF.CmdInputs = ''

A333_ewd_msg.CTR_TK_FEEDG = newEWDwarningMessage('CTR_TK_FEEDG', 'MEM1$19', 'CTR TK FEEDG', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9180)
A333_ewd_msg.CTR_TK_FEEDG.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.CTR_TK_FEEDG.CmdInputs = ''

A333_ewd_msg.GALLEY_SHED = newEWDwarningMessage('GALLEY_SHED', 'MEM1$21', 'GALLEY SHED ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9200)
A333_ewd_msg.GALLEY_SHED.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.GALLEY_SHED.CmdInputs = ''

A333_ewd_msg.FUEL_X_FEED = newEWDwarningMessage('FUEL_X_FEED', 'MEM1$20', 'FUEL X FEED ', '', 0, 0, 2, 1, 6, 0, 0, 0, 0, 9190)
A333_ewd_msg.FUEL_X_FEED.Inhibit = {0,0,0,0,0,0,0,0,0,0}
A333_ewd_msg.FUEL_X_FEED.CmdInputs = ''





--*************************************************************************************--
--** 					            LOCAL VARIABLES                 				 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				             FIND X-PLANE DATAREFS            			    	 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				             FIND X-PLANE COMMANDS                   	    	 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				             FIND CUSTOM DATAREFS             			    	 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				             FIND CUSTOM COMMANDS								**--
--*************************************************************************************--



--*************************************************************************************--
--** 				        CREATE READ-ONLY CUSTOM DATAREFS               	         **--
--*************************************************************************************--



--*************************************************************************************--
--** 				       READ-WRITE CUSTOM DATAREF HANDLERS     	        	     **--
--*************************************************************************************--



--*************************************************************************************--
--** 				       CREATE READ-WRITE CUSTOM DATAREFS                         **--
--*************************************************************************************--



--*************************************************************************************--
--** 				            CUSTOM COMMAND HANDLERS            				     **--
--*************************************************************************************--



--*************************************************************************************--
--** 				             CREATE CUSTOM COMMANDS              			     **--
--*************************************************************************************--



--*************************************************************************************--
--** 				          X-PLANE WRAP COMMAND HANDLERS              	    	 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				              WRAP X-PLANE COMMANDS                  	    	 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				         X-PLANE REPLACE COMMAND HANDLERS              	    	 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				            REPLACE X-PLANE COMMANDS                  	    	 **--
--*************************************************************************************--



--*************************************************************************************--
--** 					          OBJECT CONSTRUCTORS         		        		 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				                 CREATE OBJECTS              	     			 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				              FUNCTION DEFINITIONS         	    				 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				                   PROCESSING             	     	  			 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				                 EVENT CALLBACKS           	    	 			 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				               SUB-SCRIPT LOADING             	     			 **--
--*************************************************************************************--

-- dofile("fileName.lua")
