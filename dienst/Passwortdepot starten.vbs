' Passwortdepot starten
' Startet den lokalen Dienst unsichtbar (falls er noch nicht laeuft) und oeffnet das Passwortdepot
' als eigenes App-Fenster (Chrome oder Edge im App-Modus, ohne Adressleiste).
' Diese Datei gehoert in den Passwortdepot-Ordner (neben Passwortdepot.html und dem Ordner "dienst").
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
server = dir & "\dienst\server.js"
url = "http://127.0.0.1:47811/"
If Not fso.FileExists(server) Then
  MsgBox "Der Dienst wurde nicht gefunden:" & vbCrLf & server, 16, "Passwortdepot"
  WScript.Quit 1
End If

' Dienst starten. Laeuft er schon, beendet sich der zweite Start von selbst (Port belegt).
sh.Run "node """ & server & """", 0, False
WScript.Sleep 800

' Browser fuer das App-Fenster suchen: zuerst Chrome, sonst Edge
pf = sh.ExpandEnvironmentStrings("%ProgramFiles%")
pf86 = sh.ExpandEnvironmentStrings("%ProgramFiles(x86)%")
lad = sh.ExpandEnvironmentStrings("%LOCALAPPDATA%")
candidates = Array(pf & "\Google\Chrome\Application\chrome.exe", pf86 & "\Google\Chrome\Application\chrome.exe", lad & "\Google\Chrome\Application\chrome.exe", pf86 & "\Microsoft\Edge\Application\msedge.exe", pf & "\Microsoft\Edge\Application\msedge.exe")
browser = ""
For Each c In candidates
  If browser = "" And fso.FileExists(c) Then browser = c
Next

If browser <> "" Then
  sh.Run """" & browser & """ --app=" & url & " --window-size=1280,860", 1, False
Else
  sh.Run url   ' Notloesung: im Standardbrowser oeffnen
End If
