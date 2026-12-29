# 🔐 Passwortdepot

Ein persönlicher, portabler Passwort-Tresor: **eine HTML-Datei als Programm** und **eine verschlüsselte Tresor-Datei** (`.pwdepot`) für die Daten. Er läuft komplett lokal im Browser: ohne Installation, ohne Server und ohne Konto.

**Web-Version (ohne Daten):** https://kevincici.github.io/passwortdepot/
Dort öffnest du deine eigene Tresor-Datei `Passwortdepot.pwdepot`, zum Beispiel am Handy aus OneDrive, iCloud oder Google Drive.

> Dieses Repository enthält **nur die App, keine Daten**. Tresor-Dateien und Exporte sind per `.gitignore` ausgeschlossen.

## Sicherheit

| | |
|---|---|
| Verschlüsselung | AES-256-GCM (mit Manipulationsschutz) |
| Schlüsselableitung | PBKDF2-SHA256, 600.000 Runden, zufälliges Salt (16 Byte) |
| Umsetzung | Web Crypto API des Browsers, keine fremden Bibliotheken |
| Netzwerk | per Content-Security-Policy `default-src 'none'` vollständig gesperrt |
| Speicherort | eigene Tresor-Datei `*.pwdepot` (JSON mit Salt, IV und Geheimtext); der Browser merkt sich nur den Verweis auf die Datei |
| Sicherheitsnetz | jede Änderung zusätzlich verschlüsselt im Browser (localStorage) zwischengespeichert, bis sie in der Datei steht |

Wer das Master-Passwort vergisst, verliert die Daten. Es gibt keine Hintertür.

## Funktionen

- Frei wählbare Bereiche (z. B. Privat, Arbeit, Familie, Kinder, Schule) mit eigenem Symbol und eigener Farbe
- Einträge mit Benutzer, Passwort, Webseite, weiteren (geheimen) Feldern und Notizen
- Suche, Favoriten, Filter „Zu prüfen“
- Passwort-Generator und Stärke-Anzeige
- Sicherheitscheck: schwache, mehrfach verwendete und alte Passwörter
- Automatisches Sperren, Zwischenablage wird nach einer einstellbaren Zeit geleert
- Verschlüsseltes Backup (`.pwdepot`), CSV-Import und -Export
- Dunkel, hell oder wie das System; für Desktop und Handy angepasst

## Lokaler Dienst (empfohlen am eigenen PC)

Browser speichern Dateien nur über ihr Auswahlfenster, und das war auf dem Ziel-PC nicht zuverlässig. Darum gibt es `dienst/server.js` (Node.js, ohne Abhängigkeiten):

- liefert die App unter `http://127.0.0.1:47811` aus und liest/schreibt `Passwortdepot.pwdepot` im selben Ordner direkt
- lauscht nur auf 127.0.0.1, prüft Host und Origin, Datenzugriff nur mit eigenem Header
- speichert nur verschlüsselte Tresor-Daten und überschreibt nie einen Tresor mit anderem Salt (außer beim Master-Passwort-Wechsel)
- legt vor dem Überschreiben Sicherungen in `backup/` an (höchstens alle 10 Minuten, die letzten 50)
- gestartet per Doppelklick auf `Passwortdepot starten.vbs`, kein Autostart

Ordner: `Passwortdepot.html`, `Passwortdepot.pwdepot`, `Passwortdepot starten.vbs`, `dienst/server.js`.

## Benutzung

1. `index.html` herunterladen und z. B. als `Passwortdepot.html` speichern.
2. Mit Edge oder Chrome öffnen, ein Master-Passwort festlegen und die Tresor-Datei `Passwortdepot.pwdepot` speichern.
3. Ab dann öffnet die App diese Datei beim Start von selbst und speichert jede Änderung automatisch hinein. Nachgeprüft wird das, indem die Datei nach dem Schreiben wieder eingelesen wird.

In Firefox, Safari und am Handy gibt es keinen direkten Dateizugriff: Dort wird die Tresor-Datei ausgewählt und gelesen; „Speichern“ lädt eine neue `.pwdepot` herunter.

## Werkzeuge

| Skript | Zweck |
|---|---|
| `tools/build.js` | Baut eine App-Datei mit einmaligem Erst-Import (JSON), der beim ersten Speichern verschlüsselt wird |
| `tools/migrate.js` | Umzug von 1.x: holt den verschlüsselten Tresor aus einer alten HTML-Datei in eine `.pwdepot`-Datei (ohne Entschlüsselung) |

```bash
node tools/migrate.js alt/Passwortdepot.html Passwortdepot.pwdepot
```

## Versionen

- **Windows-Starter** (2026-12-06): Passwortdepot.exe (Quelle dienst/launcher/Passwortdepot.cs, Symbol eingebettet) startet bei Bedarf den Dienst und öffnet das App-Fenster. Grund: Startmenü und Taskleiste zeigen Symbole aus separaten .ico-Dateien bzw. von Chrome-Apps nicht zuverlässig an, Symbole in einer .exe schon.
- **Windows-App, Teil 2** (2026-12-04): Dienst startet über dienst/dienst-starten.vbs im Windows-Autostart; er liefert zusätzlich Manifest und Symbole aus (feste Liste), sodass Chrome das Passwortdepot unter http://127.0.0.1:47811 als echte App installiert, die sich an die Taskleiste anheften lässt
- **Windows-App** (2026-12-04): Starter öffnet das Passwortdepot als eigenes App-Fenster (Chrome/Edge im App-Modus) mit eigenem Symbol (dienst/passwortdepot.ico); Verknüpfungen auf dem Desktop und im Startmenü
- **2.7.1** (2026-12-29): Ist der Fingerabdruck auf dem Gerät nicht (mehr) eingerichtet, bietet die App ihn nach dem Entsperren von selbst an.
- **2.7.0** (2026-12-29): Neues Design „Noir“ (Schwarz, Grau, ein Hauch Salbei), neues Symbol. Tresor und Verschlüsselung unverändert.
- **2.6.0** (2026-12-05): Neues Erscheinungsbild im persönlichen Corporate Design „Oliveto“ (Olivgrün + Grau, kleine Rundungen), dunkle Ansicht in Graphit mit Salbei, neue Bereichsfarben und olivgrünes App-Symbol
- **2.5.0** (2026-11-29): Entsperren per Fingerabdruck (Passkey mit PRF-Erweiterung). Das Master-Passwort liegt dafür verschlüsselt nur auf dem Gerät; Schlüssel nur nach Fingerabdruck verfügbar.
- **2.4.1** (2026-11-29): Updates kommen in der installierten App sofort an (Service Worker umgeht den Zwischenspeicher); Versionsnummer auf dem Startbildschirm
- **2.4.0** (2026-11-29): Die zuletzt geöffnete Tresor-Datei wird als verschlüsselte Kopie gemerkt (v. a. am Handy). Beim Start reicht das Master-Passwort; neuere Datei per Link laden, Kopie per Link entfernen.
- **2.3.0** (2026-11-29): als App installierbar (Manifest, Symbole, Service Worker); startet auch ohne Internet. Der Service Worker speichert nur Programmdateien, nie Tresor-Daten.
- **2.2.1** (2026-11-27): Am Handy immer klassisches Öffnen der Tresor-Datei (direkter Dateizugriff von Chrome für Android ist unzuverlässig)
- **2.2.0** (2026-11-16): lokaler Dienst für zuverlässiges automatisches Speichern ohne Auswahlfenster; Schutz gegen Überschreiben durch einen anderen Tresor; automatische Sicherungen. Als lokale Datei (file://) nur klassisches Öffnen und Download.
- **2.0.1** (2026-11-16): Startbildschirm zeigt nur noch „Tresor-Datei öffnen“; „Neuen Tresor anlegen“ ist versteckt und mit Warnung versehen; ein leerer Tresor wird als `Neuer-Tresor.pwdepot` vorgeschlagen, damit er nie den echten überschreibt
- **2.0.0** (2026-11-16): Programm und Daten getrennt. Der Tresor liegt in einer eigenen `.pwdepot`-Datei, die der Browser zuverlässig speichern kann (das Überschreiben der HTML-Datei schlug in Chrome fehl). Die App merkt sich die Datei und öffnet sie beim Start; ungespeicherte Änderungen werden beim Entsperren automatisch übernommen.
- **1.2.1** (2026-11-16): Hinweis mit Download-Ersatzweg, wenn das Speichern-Fenster ohne Speichern zurückkehrt
- **1.2.0** (2026-11-16): Speichern wird nachgeprüft (Datei wird wieder eingelesen); Fehler werden angezeigt, statt still ignoriert zu werden, mit Ersatzweg über Download; jede Änderung wird verschlüsselt im Browser zwischengespeichert und beim nächsten Öffnen zur Wiederherstellung angeboten; Leiste „Noch nicht gespeichert“
- **1.1.1** (2026-11-16): klare Meldung, wenn eine Tresor-Datei geöffnet wird, die noch nie verschlüsselt gespeichert wurde
- **1.1.0** (2026-11-16): Liste und Details scrollen getrennt (geöffneter Eintrag immer sichtbar, mit Einblend-Animation); Generator-Anzeige kompakter
- **1.0.1** (2026-11-16): Web-Version zeigt zuerst „Meine Tresor-Datei öffnen“ (für das Handy)
- **1.0.0** (2026-11-16): erste Version
