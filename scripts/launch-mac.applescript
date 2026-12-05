-- The Manelly app (install-mac.sh compiles it with osacompile): opens Manelly in the browser - and when it is not
-- running yet, starts it first in the background, while a progress window shows how far it is. When the start fails,
-- a dialog says why. scripts/launch-mac.sh in the Manelly folder does the work and says what to show, so updates of
-- Manelly reach the app too. The installer writes that folder into Contents/Resources/manelly-install.
--
-- Keep this file ASCII: every text with umlauts comes from launch-mac.sh.

on ask(subcommand)
	set infoFile to quoted form of (POSIX path of (path to me) & "Contents/Resources/manelly-install")
	set reply to do shell script "root=$(sed -n 's/^root=//p' " & infoFile & ") && exec /bin/bash \"$root/scripts/launch-mac.sh\" " & subcommand
	return paragraphs of reply
end ask

on joined(someLines)
	set saved to AppleScript's text item delimiters
	set AppleScript's text item delimiters to linefeed
	set someText to someLines as text
	set AppleScript's text item delimiters to saved
	return someText
end joined

-- fail, a title, the log worth opening (or nothing), the reason.
on showFailure(reply)
	set heading to item 2 of reply
	set logFile to item 3 of reply
	set details to my joined(items 4 thru -1 of reply)
	if logFile is "" then
		display dialog details with title heading buttons {"Schliessen"} default button 1 with icon caution
	else
		set choice to button returned of (display dialog details with title heading buttons {"Log anzeigen", "Schliessen"} default button 2 with icon caution)
		if choice is "Log anzeigen" then do shell script "open " & quoted form of logFile
	end if
end showFailure

on run
	try
		set reply to my ask("start")
		set waited to false
		if item 1 of reply is "started" then
			set waited to true
			set pollArguments to item 2 of reply
			set progress total steps to -1
			set progress completed steps to 0
			set progress description to item 3 of reply
			set progress additional description to item 4 of reply
			repeat
				delay 0.5
				set reply to my ask("poll " & pollArguments)
				if item 1 of reply is not "wait" then exit repeat
				set progress additional description to item 2 of reply
			end repeat
		end if
		if item 1 of reply is "open" then
			if waited then
				set progress description to item 3 of reply
				set progress additional description to ""
				delay 0.7
			end if
			open location (item 2 of reply)
		else
			if waited then
				set progress description to item 2 of reply
				set progress additional description to ""
			end if
			my showFailure(reply)
		end if
	on error message number errorNumber
		-- Stop in the progress window: Manelly goes on starting in the background; the app opens it once it is there.
		if errorNumber is -128 then return
		display dialog "Manelly konnte nicht gestartet werden: " & message with title "Manelly" buttons {"Schliessen"} default button 1 with icon caution
	end try
end run
