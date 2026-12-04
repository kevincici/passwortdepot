' Passwortdepot – Dienst im Hintergrund starten (fuer den Windows-Autostart)
' Startet nur den lokalen Dienst unsichtbar, ohne Fenster. Laeuft er schon, beendet sich der zweite Start von selbst.
' Liegt im Ordner "dienst" des Passwortdepots.
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
server = fso.GetParentFolderName(WScript.ScriptFullName) & "\server.js"
If fso.FileExists(server) Then sh.Run "node """ & server & """", 0, False
