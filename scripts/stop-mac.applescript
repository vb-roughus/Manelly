-- The app "Manelly beenden" (install-mac.sh compiles it with osacompile): ends a Manelly that the Manelly app started
-- in the background, through scripts/launch-mac.sh in the Manelly folder, which the installer writes into
-- Contents/Resources/manelly-install.
--
-- Keep this file ASCII: every text with umlauts comes from launch-mac.sh.

on run
	set infoFile to quoted form of (POSIX path of (path to me) & "Contents/Resources/manelly-install")
	try
		set message to do shell script "root=$(sed -n 's/^root=//p' " & infoFile & ") && exec /bin/bash \"$root/scripts/launch-mac.sh\" stop"
		display dialog message with title "Manelly" buttons {"OK"} default button 1 with icon note
	on error message
		display dialog "Manelly konnte nicht beendet werden: " & message with title "Manelly" buttons {"OK"} default button 1 with icon caution
	end try
end run
