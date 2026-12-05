# Manelly

Ein Web-Tool für deinen [Jellyfin](https://jellyfin.org)-Server: Server-Management, Medien durchsuchen und
Troubleshooting an einem Ort.

## Funktionen

Aufklappbares – Menügruppen wie **Konvertierungen**, **Server** und **Links**, Abschnitte im Dashboard, Filter, Staffeln, Pfade – ist
nach jedem Laden der Seite eingeklappt. Eine eingeklappte Menügruppe zeigt, wenn eine ihrer Seiten offen ist. Im Menü
ist immer nur eine Gruppe offen: Öffnet man eine andere, klappt die vorherige zu; beides gleitet animiert auf und zu (auf
dem Handy seitwärts). Auch der Wechsel zu einer anderen Seite ist animiert: Die bisherige blendet aus, die neue gleitet
herein, das Menü bleibt stehen (in Browsern mit View Transitions; mit «Bewegung reduzieren» ohne Animation).

Links neben der Glocke zeigt das **Streams-Symbol** auf jeder Seite, wie viele gerade streamen (kleine Zahl), und
klappt per Klick eine Übersicht auf: Titel, wer auf welchem Gerät, Wiedergabeart (Direct Play, Direct Stream,
Transcode), Bitrate, Fortschritt und ein Warnzeichen, wenn die Diagnose etwas gefunden hat; ein Klick führt zum
Dashboard mit allen Details.

**Meldungen** stehen nie oben auf der Seite, sondern in der **Glocke** oben rechts (auf dem Handy in der Leiste neben
dem Zahnrad, sonst in der Ecke, die beim Scrollen mitkommt). Läuft etwas – z. B. ein Update von Manelly oder dem Agent –,
dreht sich ein kleines Rad an der Glocke; neue Meldungen zählt eine Zahl, rot, wenn ein Fehler dabei ist. Ein Klick
klappt die Liste auf: mit Zeitpunkt, Link zu den Details und einem × zum Entfernen (oder «Alle entfernen»).

Seiten mit mehreren Themen zeigen diese als **Reiter** statt als Kästen untereinander: **Einstellungen**, **Server →
Allgemein**, **Agent**, **JDownloader** (auch seine Einstellungen hinter dem Zahnrad), **Discs** und **Konvertierungen →
Einstellungen**. Der offene Reiter steht in der Adresse (z. B. `/settings?tab=network`), so führen Links direkt dorthin
und ein Neuladen bleibt dort; die Pfeiltasten wechseln zwischen den Reitern. Ein Reiter gleitet je nach Richtung von
rechts oder links herein.

### Dashboard

Live-Übersicht der laufenden Streams:

- Alle aktiven Wiedergaben mit Cover, Benutzer, Gerät, Client und Fortschritt (läuft flüssig mit, Aktualisierung alle 5 s)
- Wiedergabeart wie im Jellyfin-Dashboard: **Direct Play**, **Remux**, **Direct Stream** oder **Transcode**, inklusive der
  eingestellten Hardware-Beschleunigung
- Quelle → Ziel für Video, Audio, Untertitel und Container, z. B. `4K · HEVC · HDR10 → 1080p · H.264`
- **Transcode-Gründe auf Deutsch erklärt** – ein Klick zeigt, welche Eigenschaft der Datei das Problem ist (z. B.
  «Dolby Vision Profil 7 mit Enhancement Layer» oder «Level 5.1»), was Jellyfin daraus macht und wie man es behebt
- Erklärt auch Transcodes, für die Jellyfin keinen eigenen Grund nennt, z. B. warum TrueHD 7.1 als AAC 5.1 ankommt:
  Beim Umpacken in einen Streaming-Container nimmt der Client TrueHD nicht an
- Meldet Jellyfin zu einem Transcode keine Details (das passiert z. B., wenn dasselbe Gerät zwei Sitzungen hat, etwa zwei
  Browser-Tabs), holt Manelly sie von der anderen Sitzung des Geräts, nimmt die zuletzt gemeldeten oder liest aus dem
  FFmpeg-Protokoll, was transcodiert wird – ein Wechsel des Video-Codecs zeigt dann den vermutlichen Grund
- Fortschritt des Transcoders als Puffer im Fortschrittsbalken
- **Stream-Diagnose** pro Wiedergabe, jeweils mit konkretem Tipp, wo man in Jellyfin ansetzt:
  - Kommt der Server mit dem Transcoding nach? Tempo im Verhältnis zur Bildrate (z. B. 0.7× Echtzeit) und Vorlauf
    gegenüber der Wiedergabe
  - Transcoding ganz ohne Hardware-Beschleunigung, Codecs, die trotz Hardware-Beschleunigung in Software dekodiert
    werden (z. B. HEVC oder HEVC 10 bit nicht aktiviert), ausgeschaltete Hardware-Kodierung
  - Ob wirklich die Hardware arbeitet: Manelly liest dazu das FFmpeg-Protokoll des Transcodes aus Jellyfin und nennt den
    Grund, wenn trotzdem in Software kodiert wird (Hardware-Kodierung aus, Beschleunigung passt nicht zum System, z. B.
    VA-API unter Windows, Disc-Abbild, oder der Encoder fehlte beim Start von Jellyfin) – samt Fehlermeldungen von FFmpeg
  - HDR, das ohne Tone-Mapping (blasse Farben) oder in Software (sehr rechenintensiv) in SDR transcodiert wird
  - Welches Limit die Bitrate drückt: Benutzer- oder Server-Limit für den Fernzugriff oder die Qualitätseinstellung im Client
  - Hohe Bitraten über das Internet

  Dafür liest Manelly die Transcoding-Einstellungen, das Fernzugriff-Limit und die Benutzer-Limits aus Jellyfin (höchstens
  einmal pro Minute; der API-Schlüssel braucht Administratorrechte, was bei im Dashboard erstellten Schlüsseln der Fall ist)
- Kennzahlen: aktive Streams (mit den Benutzern, die gerade schauen), Direct Play / Direct Stream / Transcodes (inkl. wie
  viele nicht nachkommen), geschätzte Bandbreite
- Lokal oder extern verbunden (anhand der IP-Adresse)
- Laufende und in den letzten 12 Stunden beendete [Konvertierungen](#konvertierungen-mit-agent) mit Fortschritt (mit Agent),
  eingeklappt (die Überschrift zeigt, wie viele laufen) – ein Klick klappt den Abschnitt auf
- Ein Klick auf die Kachel **Transcodes** zeigt die **Auslastung des Servers** (mit Agent): CPU und GPU (pro Einheit wie
  Video-Dekodierung, Video-Kodierung, Videoverarbeitung, 3D), jeweils mit dem Anteil von Jellyfins FFmpeg und einer
  laufenden Konvertierung, einem Verlauf der letzten 10 Minuten und den einzelnen FFmpeg-Prozessen. Der Agent misst nur,
  solange die Anzeige offen ist (danach noch 10 Minuten). GPU-Werte gibt es auf Windows 10/11 für jede Grafikkarte mit
  aktuellem Treiber, auf Linux nur für AMD und ohne Anteil pro Prozess
- Ein Klick auf die Kachel **Bandbreite** klappt die Details auf: die aktuelle Bitrate jedes Streams (gesamt und davon
  nach extern) und darunter das **Netzwerk des Jellyfin-Servers** (mit Agent): Senden und Empfangen der unter
  Einstellungen gewählten Schnittstellen mit ihren Rollen, Auslastung gemessen an der Link-Geschwindigkeit (ab 70 % gelb, ab 90 % rot) und
  der Verlauf der letzten 10 Minuten. Der Agent misst nur die gewählten Schnittstellen und nur, solange das Dashboard
  offen ist (danach noch 10 Minuten) – so ist der Verlauf beim Aufklappen schon da

### Medien

Filme und Serien durchsuchen und filtern:

- Titelsuche, Filme/Serien, Genre, Erscheinungsjahr, Bewertung, Altersfreigabe und Bibliothek
- **Video-Filter:** Auflösung, Dynamikumfang (Dolby Vision, Dolby Vision P7, HDR10, …) und Codec (HEVC, H.264, AV1, VP9,
  MPEG-4, …)
- **Tonspur-Filter** nach Sprache, Format (Dolby Atmos, DTS:X, TrueHD, DTS-HD MA, Dolby Digital Plus, …) und Kanälen. Die
  Bedingungen gelten für **dieselbe Spur**: «Deutsch in Dolby Atmos» findet nur Titel mit einer deutschen Atmos-Spur, nicht
  solche mit deutscher DTS- und englischer Atmos-Spur
- Schnellwahl **«Deutsch in Dolby Atmos»** und **«Ohne deutsche Tonspur»**; jeder Tonspur-Filter lässt sich auch umkehren
  («fehlt»)
- Serien zeigen, in wie vielen Folgen die gesuchte Spur vorhanden ist; optional nur Serien, bei denen alle Folgen passen
- Detailansicht mit allen Tonspuren und der Dateigrösse jeder Version bzw. den Tonspuren jeder Folge und Link zum Titel in Jellyfin;
  bei einer Serie scannt **«Diese Serie scannen»** nur ihren Ordner (siehe unten)
- **«Deutsche Tonspur zuerst»** (mit Agent ab 0.38.0): Spielt Jellyfin einen Film auf Englisch, obwohl er eine deutsche
  Tonspur hat, ist meist die englische als «Standard» markiert – z. B. bei gerippten DVDs, denn MakeMKV markiert die erste.
  Der Knopf in der Detailansicht macht die deutsche Spur in den MKV-Dateien zum Standard (mkvpropedit, nur der Kopf der
  Datei ändert sich) und setzt sie auf Wunsch an die erste Stelle (mkvmerge schreibt die Datei dafür neu, ohne etwas neu
  zu kodieren – für Apps wie Infuse, die einfach die erste Spur nehmen). Untertitel in einer anderen Sprache verlieren
  ihre Standard-Markierung, erzwungene bleiben. Bei einer Serie gilt das für alle Folgen. Der Agent arbeitet im
  Hintergrund, Jellyfin erfährt von jeder geänderten Datei und liest sie neu ein. Bei einem Film erscheint der Knopf nur,
  wenn es etwas zu ändern gibt. Sprache und «an die erste Stelle» stellst du unter Server → Discs → Einstellungen ein
- **Treffer in eine Sammlung übernehmen:** alle Titel der aktuellen Suche zu einer bestehenden Jellyfin-Sammlung
  hinzufügen oder eine neue anlegen. Manelly zeigt vorher, wie viele schon drin sind, und fügt nur die fehlenden hinzu
- Tonspur- und Video-Filter sind eingeklappt und zeigen dann eine Zusammenfassung, z. B. «4K · Dolby Vision · HEVC»
- Filter stehen in der URL – eine Suche lässt sich als Lesezeichen speichern
- **«Titel fehlt?»** sucht einen Titel direkt in Jellyfin und erklärt, warum er in Manelly nicht erscheint: von aktiven
  Filtern ausgeblendet, noch nicht eingelesen, falscher Bibliothekstyp (z. B. «Heimvideos»), von Jellyfin als «Video»
  statt als Film geführt oder von Jellyfin bei der Abfrage seiner Bibliothek nicht ausgeliefert. Dazu liest die Prüfung
  die Bibliothek genau so wie Manelly beim Einlesen; ein «Hinzugefügt»-Datum in der Zukunft wird angezeigt

Manelly liest dafür einmal alle Filme, Serien und Folgen samt Tonspuren aus Jellyfin ein und frischt diesen Index im
Hintergrund auf, wenn er älter als 15 Minuten ist (oder sofort mit «Neu einlesen»). Kann Jellyfin die Medieninfos eines
einzelnen Titels nicht liefern (etwa weil eine neue Datei noch analysiert wird), nimmt Manelly ihn ohne Tonspuren auf und
zeigt «ohne Medieninfos» an, statt das ganze Einlesen abzubrechen. Dolby Atmos und DTS:X erkennt Jellyfin
am Codec-Profil der Tonspur (z. B. «Dolby TrueHD + Dolby Atmos»). Wurde eine Datei mit einer älteren Jellyfin-Version
gescannt, fehlt das Profil eventuell. Dann bei den betroffenen Titeln in Jellyfin «Metadaten aktualisieren» mit «Alle
Metadaten ersetzen» ausführen (Achtung: überschreibt manuell geänderte Metadaten) und danach in Manelly «Neu einlesen».

**Mediatheken scannen:** Neben «Neu einlesen» öffnet «Mediatheken scannen» ein Menü: **Alle Mediatheken** startet den
Scan aller Mediatheken in Jellyfin (dieselbe Aufgabe «Medienbibliothek scannen» wie in Jellyfins Dashboard), ein Klick
auf eine einzelne Mediathek scannt **nur diese** – viel schneller, wenn andere gross sind, etwa Serien mit vielen
Ordnern. Jellyfin sucht in den Ordnern nach neuen, geänderten und gelöschten Dateien, Manelly zeigt den Fortschritt im
Knopf. Ist der Scan fertig – auch einer aller Mediatheken, der in Jellyfin selbst gestartet wurde –, liest Manelly die
Medien sofort neu ein, sodass neue Titel gleich auftauchen. Den Scan einer einzelnen Mediathek kann Jellyfin nicht
abbrechen.

**Einzelne Serie scannen:** Bei Serien-Mediatheken bietet das Menü zusätzlich **Einzelne Serie …**: Serie – im Feld
tippen sucht sie, alle getippten Wörter in beliebiger Reihenfolge, ohne auf Gross-/Kleinschreibung und Akzente zu achten;
Pfeiltasten und Enter wählen – und, wenn sie Staffelordner hat, auf Wunsch eine Staffel wählen (beides aus Jellyfin, mit dem Ordner dazu) – Jellyfin sucht dann nur
in diesem Ordner nach neuen, geänderten und gelöschten Dateien, meist in Sekunden statt Minuten. Dasselbe macht
«Diese Serie scannen» in der Detailansicht einer Serie. Jellyfin meldet für diesen Scan keinen Fortschritt; Manelly liest
die Medien nach einer halben und nach zwei Minuten neu ein. Eine ganz neue Serie, deren Ordner Jellyfin noch nicht
kennt, findet nur der Scan der Mediathek.

### Server

Im Menü öffnet und schliesst «Server» fünf Seiten: **Allgemein**, **Agent**, **JDownloader**, **Discs** und **Extracted**. **Allgemein**
hat die Reiter Manelly, Mediatheken, Hardware-Beschleunigung und Letzte Transcodes, **Agent** die Reiter Verbindung und
Prozess.

- **Allgemein – Manelly selbst:** Stand (Git-Commit), Rechner, Prozess-ID, Startzeit und das letzte Update; neu
  starten und aktualisieren unter **Einstellungen → Updates** – siehe [Manelly aktualisieren](#manelly-aktualisieren)
- **Allgemein – Mediatheken:** die Mediatheken von Jellyfin mit ihren Ordnern, wann der letzte Scan aller Mediatheken
  lief und wie er ausging; den Scan aller Mediatheken **starten** und **abbrechen**, mit Fortschritt in Prozent; mit
  «Scannen» bei einer Mediathek nur diese scannen, mit eigenem Fortschritt; bei Serien-Mediatheken mit «Serie …» nur
  eine einzelne Serie oder Staffel
- **Allgemein – Hardware-Beschleunigung prüfen:** Einstellungen von Jellyfin im Überblick (Beschleunigung, Hardware-Kodierung,
  Hardware-Dekodierung, HEVC 10 bit, Tone-Mapping, FFmpeg) mit Hinweisen, was nicht passt – z. B. HEVC nicht für die
  Hardware-Dekodierung eingeschaltet (Jellyfins Standard) oder eine Beschleunigung, die es auf dem System nicht gibt
- **Letzte Transcodes** aus den FFmpeg-Protokollen: dekodiert/kodiert in Hardware oder Software, Fehlermeldungen
- **Hardware testen** (mit [Agent](#agent-auf-dem-jellyfin-server-windows)): Das FFmpeg von Jellyfin kodiert und
  dekodiert auf dem Server ein paar Sekunden Testbild mit der eingestellten Beschleunigung – so zeigt sich, ob Treiber und
  Grafikeinheit wirklich funktionieren
- **Agent:** Verbindung zum [Agent](#agent-auf-dem-jellyfin-server-windows) einrichten, seine Werkzeuge, Version,
  Prozess-ID, Startzeit, die Netzlaufwerke (mit **Anmeldedaten fürs NAS**, siehe Agent-Installation) und das letzte
  Update sehen und ihn **beenden**. Neu starten und aktualisieren unter **Einstellungen → Updates**: Aktualisieren
  sucht zuerst eine neuere Version (`git fetch`) und lässt alles, wie es ist, wenn es keine gibt; sonst holt es sie mit
  `git pull`, installiert bei Bedarf die Abhängigkeiten und baut den Agent, **während er weiterläuft**, und startet ihn
  erst danach neu. Jeder Schritt erscheint dort, auch nach einem Neuladen oder in einem anderen Browser; klappt etwas
  nicht, läuft die bisherige Version weiter
- **JDownloader:** Downloads und Link Grabber, Einstellungen hinter dem Zahnrad – siehe [Downloads](#downloads-jdownloader-mit-agent)

### Konvertierungen (mit Agent)

Dolby Vision **Profil 7** (UHD-Blu-ray-Remuxe) spielen viele Geräte nicht ab, Profil 8.1 schon. Ein kleiner Agent auf dem
Jellyfin-Server konvertiert solche Dateien direkt dort. Im Menü ist **Konvertierungen** aufklappbar: **Übersicht** (laufende
und fertige Konvertierungen), **Backups** (die im Arbeitsordner behaltenen Originale) und **Einstellungen** (Reiter Zeitplan
und Arbeitsordner, dort auch Kopieren begrenzen).

- In den Medien mit dem Filter **«Dolby Vision P7»** die Kandidaten finden, Titel öffnen, **«In Profil 8.1 konvertieren»**
- Speicherort wählen: **neben dem Original** (Jellyfin zeigt beide als Versionen), **Original ersetzen** (das Original
  wandert in einen Backup-Ordner `.manelly-backup`, den Jellyfin ignoriert; mit Arbeitsordner siehe unten) oder **ein anderer Ordner** einer
  Jellyfin-Bibliothek (z. B. eine UHD-Bibliothek), mit Unterordner und Dateiname. Speicherort, «Wo konvertieren» und «Wann»
  sind Auswahllisten; vorgewählt ist, was bei der letzten Konvertierung in diesem Browser gewählt war (soweit es passt)
- Der Agent löst die Videospur heraus (ffmpeg), konvertiert die Dolby-Vision-Daten (`dovi_tool -m 2 convert --discard`) und
  setzt die Datei mit allen Ton- und Untertitelspuren, Kapiteln und Anhängen neu zusammen (mkvmerge). Das Bild wird nicht
  neu kodiert; der Enhancement Layer fällt weg (bei «FEL»-Dateien geht dessen Zusatzinformation verloren)
- **Arbeitsordner** (ab Agent 0.17.0): Unter **Konvertierungen → Einstellungen** einen Ordner auf einer schnellen Platte des
  Jellyfin-Servers eintragen (z. B. `E:\Manelly` auf einer zusätzlichen SSD; den Ordner zuerst anlegen). Im
  Konvertierungsdialog ist dann **«Im Arbeitsordner»** vorgewählt: Der Agent kopiert das Original dorthin, konvertiert dort und
  kopiert das Ergebnis zurück – an den gewählten Speicherort, wie oben. Der Speicher, auf dem die Filme liegen (z. B. das
  NAS), wird so nur beim Hin- und Zurückkopieren belastet statt während der ganzen Konvertierung. Im Arbeitsordner braucht es
  etwa die dreifache Dateigrösse, am Ziel nur noch die einfache. Das Kopieren zeigt Fortschritt, lässt sich pausieren und
  macht nach einer Unterbrechung dort weiter, wo es war. Liegt das Ziel auf derselben Platte wie der Arbeitsordner, wird das
  Ergebnis nicht zurückkopiert, sondern nur verschoben – im Nu (ab Agent 0.44.0). **«Direkt am Speicherort»** konvertiert wie
  bisher dort, wo die Datei liegt
- **Platz im Arbeitsordner:** Unter **Konvertierungen → Einstellungen** zeigt ein Balken, wie voll die Platte des
  Arbeitsordners ist – frei, Gesamtgrösse (ab Agent 0.25.0), wie viel davon die **Backups** belegen, und bis zu welcher
  Filmgrösse der Platz für eine Konvertierung reicht. Unter 20 % frei wird der Balken gelb, unter 10 % rot
- **Kopieren begrenzen** (ab Agent 0.21.0, in Mbit/s ab Agent 0.23.0): Unter **Konvertierungen → Einstellungen** beim Arbeitsordner einstellen, wie schnell das Hin- und Zurückkopieren sein
  darf, damit auf dem Speicher genug für Streams bleibt. **Automatisch während Streams**: einmal eintragen, was der
  Speicher insgesamt schafft (den gemessenen Höchstwert, z. B. 1600 Mbit/s; zu sehen bei einer Konvertierung unter «Auslastung
  der Storage-Schnittstelle», «Zusammen»). Solange jemand streamt, kopiert der Agent höchstens mit 85 % dieses Werts
  − Bitrate der laufenden Streams (geschätzt aus ihren Dateien) − 20 Mbit/s Reserve, mindestens aber mit 8 Mbit/s; ohne
  Streams mit voller Geschwindigkeit. Die 15 % Luft (ab Agent 0.24.0) braucht es, weil ein Stream seine Datei in vielen
  kleinen Stücken liest: Ist der Speicher fast voll ausgelastet, wartet jedes Stück hinter den grossen Blöcken der Kopie,
  und der Stream stockt, obwohl die Summe der Bitraten noch passt. Dazu zählt der gemessene Höchstwert auch den
  Netzwerk-Overhead mit, das Limit nur die Dateidaten.
  Ein Limit, das ein älterer Agent in MB/s gespeichert hat, rechnet der Agent beim Update in Mbit/s um.
  Er fragt Jellyfin dafür alle 15 Sekunden, und nur während er kopiert; weiss er nichts über Streams, rechnet er mit einem
  UHD-Stream. **Immer**: ein festes Limit. Die Konvertierungskarte zeigt, wenn und warum gerade gebremst wird. Die
  Konvertierungsschritte im Arbeitsordner selbst und «Direkt am Speicherort» sind nicht begrenzt
- **Originale im Arbeitsordner** (ab Agent 0.18.0): Bei **«Original ersetzen»** im Arbeitsordner kommt das Original nicht in
  `.manelly-backup` auf dem Speicher, sondern bleibt als die Kopie, die schon im Arbeitsordner liegt, in dessen Unterordner
  `Originale`. Auf dem Speicher wird es erst ganz am Schluss gegen die konvertierte Datei getauscht – bis dahin spielt
  Jellyfin es normal ab. Hat sich das Original während der Konvertierung verändert, bleibt es, wie es ist. **Konvertierungen →
  Backups** listet diese Originale mit Herkunft, Grösse und Alter: länger als 30 Tage aufbewahrt **gelb**, länger
  als 90 Tage **rot**. Passt das Ergebnis, dort **«Löschen»** (mit Rückfrage). Der Agent löscht nur Originale, die er
  selbst dort abgelegt hat. «Neben dem Original» und «Anderer Ordner» lassen das Original auf dem Speicher
- **Sofort** oder **nach Zeitplan**: Unter **Konvertierungen → Einstellungen** ein Zeitfenster (z. B. 01:00–07:00, Uhrzeit des
  Jellyfin-Servers) und/oder «nur wenn niemand streamt» einstellen. Geplante Konvertierungen startet der Agent selbst, auch
  wenn Manelly nicht läuft. Beginnt ein Stream, pausiert die Konvertierung und macht später beim zuletzt fertigen Schritt
  weiter; nach einem Stream wartet der Agent noch 5 Minuten. Eine laufende Konvertierung darf über das Ende des Zeitfensters
  hinaus fertig werden. **«Jetzt starten»** übergeht den Zeitplan.
- **Pausieren und Fortsetzen** (ab Agent 0.12.0): «Pausieren» hält das gerade laufende Werkzeug (ffmpeg, dovi_tool oder
  mkvmerge) an Ort und Stelle an – es braucht dann keine Rechenzeit und keine Plattenzugriffe mehr –, «Fortsetzen» lässt es
  genau dort weiterlaufen. Andere Konvertierungen warten so lange. Lässt Windows das Anhalten nicht zu, wird die Konvertierung
  stattdessen unterbrochen und macht beim Fortsetzen beim zuletzt fertigen Schritt weiter. Eine pausierte Konvertierung
  bleibt auch über einen Neustart des Agents pausiert
- Übersteht Neustarts des Servers: Wartende Konvertierungen bleiben eingeplant, eine unterbrochene macht nach dem Neustart
  beim zuletzt fertigen Schritt weiter (wird der Agent fünfmal mitten in derselben Konvertierung beendet, gibt er sie auf)
- **Nie «Fertig» mit einer unvollständigen Datei** (ab Agent 0.22.0): Nach dem Zusammensetzen prüft der Agent, ob die neue
  Datei so lange läuft wie das Original, und nach jedem Kopieren, ob die Kopie gleich gross ist. Stimmt etwas nicht,
  schlägt die Konvertierung mit einer Meldung fehl und das Original bleibt, wie es ist
- **Konvertierungen → Übersicht** mit Dateigrösse (ab Agent 0.20.0; auch im Dashboard), Dauer einer fertigen Konvertierung – so
  lässt sich abschätzen, wie lange die nächste dauert –, Fortschritt mit dem aktuellen Tempo des laufenden Schritts in Mbit/s
  (ab Agent 0.21.0; gemessen daran, wie schnell die Datei wächst, die der Schritt schreibt), Wartegrund, Pausieren, Abbrechen, aufklappbarer **Auslastung der
  Storage-Schnittstelle** und der Ausgabe des Werkzeugs bei Fehlern; danach meldet der Agent die neue Datei an Jellyfin,
  damit sie gleich erscheint. Eine Konvertierung kodiert das Bild nicht neu, sie kopiert vor allem – CPU und GPU haben
  wenig zu tun, das Tempo bestimmt der Weg zum Speicher. Darum zeigt die Karte Lesen, Schreiben und beides zusammen
  (in Mbit/s) der Schnittstelle(n) mit der Rolle **Storage** (ab Agent 0.19.0, siehe [Rollen](#agent-auf-dem-jellyfin-server-windows)),
  die Auslastung gemessen am Link und den Verlauf der letzten 10 Minuten
- Für Zeitplan und Meldung gibt Manelly dem Agent die Jellyfin-Adresse und den API-Schlüssel (gespeichert in
  `agent\data\settings.json` auf dem Jellyfin-Server)
- Manelly nennt dem Agent jede Datei, jeden Zielordner (aus Jellyfin) und den Arbeitsordner – der Agent durchsucht keine
  Laufwerke, prüft vorher den freien Platz (direkt etwa doppelte Dateigrösse, mit Arbeitsordner siehe oben) und
  überschreibt nie eine Datei

Einrichtung: siehe [Agent auf dem Jellyfin-Server](#agent-auf-dem-jellyfin-server-windows).

### Downloads (JDownloader, mit Agent)

Läuft auf dem Jellyfin-Server JDownloader 2, zeigt und steuert Manelly ihn über den Agent:

- Abschnitt **Downloads** im Dashboard (eingeklappt, ein Klick klappt ihn auf): Zustand und Gesamttempo, die Pakete mit Fortschritt, Tempo und
  Restzeit, darunter die fertigen
- **Entpacken** nach dem Download (ab Agent 0.10.0): Ein Paket, dessen Archive JDownloader gerade entpackt, bleibt
  oben in der Liste, mit «Entpacken 40 %» und blauem Balken; schlägt das Entpacken fehl (z. B. falsches Passwort),
  steht es rot mit dem Grund von JDownloader da. Erfolgreich entpackte Pakete zählen zu den fertigen («entpackt»)
- Seite **Server → JDownloader** mit drei Reitern (der Entpack-Ordner hat seine eigene Seite, siehe
  [Extracted](#extracted-entpack-ordner-mit-agent)). Wo es Häkchen gibt, kreuzt ein **Shift-Klick** alles zwischen dem
  zuletzt angeklickten Eintrag und diesem an (oder ab) – Pakete untereinander, Dateien bzw. Links innerhalb eines Pakets,
  Einträge innerhalb eines Ordners:
  - **Downloads:** alle Pakete; ein Klick auf ein Paket klappt seine **einzelnen Dateien (Parts)** auf, jede mit
    Fortschritt, Tempo, Restzeit, Status und ob sie entpackt ist; «Fertige ausblenden» zeigt nur die Dateien, die noch
    nicht fertig sind (die Wahl gilt auch für die nächsten Pakete). Die fertigen Pakete klappen ebenfalls auf.
    **Starten, Stoppen, Pausieren, Fortsetzen** und das **Tempo-Limit** von JDownloader
    überschreiben (gilt sofort, auch während des Bremsens beim Streamen). Tempo und Limits zeigt Manelly in Mbit/s, wie
    alle Datenraten.
    **Löschen** (ab Agent 0.29.0): Pakete und – im aufgeklappten Paket – einzelne Dateien ankreuzen, die fertigen
    Pakete auch alle auf einmal, dann «Löschen». Der Dialog zeigt, was aus der Download-Liste verschwindet; auf Wunsch
    löscht JDownloader **auch die heruntergeladenen Dateien** (Archive und angefangene Teile) – was daraus schon
    entpackt wurde, bleibt. Wird ein Paket gerade entpackt, warnt der Dialog davor
  - **Link Grabber:** was JDownloader gesammelt hat, nach Paketen, mit dem Status jedes Links (online, offline,
    unbekannt) und ob er noch sammelt. Pakete und – im aufgeklappten Paket – einzelne Links **per Häkchen auswählen**
    (z. B. ein Paket ohne seinen Offline-Teil) und mit «Auswahl in die Downloads» übernehmen; ein Paket mit seinem
    Knopf geht auch direkt, «Alle in die Downloads» nach einer Rückfrage mit Paketen, Links und Grösse. **Löschen** (ab Agent 0.29.0) entfernt die Auswahl oder – mit dem
    Papierkorb – ein Paket aus dem Link Grabber, nach einer Rückfrage.
    **DLC-Dateien** (ab Agent 0.15.0) mit «DLC hochladen» auswählen oder auf den Link Grabber ziehen, auch mehrere
    auf einmal (je höchstens 1 MB): Manelly gibt sie über den Agent an JDownloader weiter, der sie entschlüsselt – die
    Pakete erscheinen ein paar Sekunden später im Link Grabber
    **Click'n'Load** (ab Agent 0.32.0): Ein Klick auf «Click'n'Load» auf einer Seite (z. B. filecrypt) schickt die Links
    an einen JDownloader auf dem eigenen Rechner, also an `127.0.0.1:9666`. Manelly nimmt sie dort an und übergibt sie
    samt **Paketname** und **Entpack-Passwort** über den Agent dem JDownloader auf dem Jellyfin-Server; sie erscheinen
    im Link Grabber. Verschlüsselte Links (CNL2) entschlüsselt Manelly selbst: Den Schlüssel liest es aus der kleinen
    JavaScript-Funktion der Seite, ohne deren Code auszuführen – steckt er in aufwendigerem JavaScript, nennt Manelly
    das. Ein doppelter Klick innert einer Minute übergibt nichts zweimal. Einrichten in den JDownloader-Einstellungen
    (Zahnrad) im Reiter «Click'n'Load», dort steht auch, was zuletzt ankam:
    - **Windows und andere Rechner:** die **Browser-Erweiterung** für Chrome und Edge. «Erweiterung herunterladen»
      liefert eine ZIP, die die Adresse von Manelly schon kennt; entpacken, unter `edge://extensions` bzw.
      `chrome://extensions` den Entwicklermodus einschalten und «Entpackte Erweiterung laden» (Edge: «Entpackt laden»)
      mit dem Ordner `manelly-clicknload`. Die Erweiterung antwortet den Seiten an Stelle von JDownloader (sie sehen
      ihn «laufen» und bekommen «success») und reicht die Links an Manelly weiter. Dafür braucht sie Zugriff auf alle
      Seiten; sie reagiert aber nur auf Anfragen an `127.0.0.1:9666`. Ein Klick auf ihr Symbol zeigt die Adresse von
      Manelly (änderbar) und was zuletzt übergeben wurde; ein grünes ✓ bzw. rotes ! am Symbol meldet den letzten Klick
    - **Der Rechner mit Manelly** (z. B. der Mac): Manelly lauscht selbst auf `127.0.0.1:9666`, ohne Erweiterung
      (abschaltbar). Läuft dort schon ein JDownloader, meldet Manelly den belegten Port. Neuere Chrome-Versionen
      fragen beim ersten Mal, ob die Seite auf Geräte im lokalen Netzwerk zugreifen darf – zulassen
  - **Premium-Accounts** (ab Agent 0.13.0): die in JDownloader eingerichteten Accounts mit Hoster, Benutzer und Zustand
    (aktiv, vorübergehend gesperrt, abgelaufen, ungültig, ausgeschaltet), dem **restlichen Traffic** (mit Balken, oder
    «unbegrenzt») und wie lange das **Premium** noch läuft (rot ab sieben Tagen). «Neu prüfen» lässt JDownloader die
    Hoster sofort nach den aktuellen Werten fragen
- Die Einstellungen liegen hinter dem **Zahnrad** oben rechts auf dieser Seite: im Reiter «JDownloader» einbinden,
  Adresse, Entpack-Ordner und das Bremsen beim Streamen, im Reiter «Click'n'Load» die Übergabe von Links aus dem Browser
- **Bremsen, solange jemand streamt** (in den JDownloader-Einstellungen): Beginnt ein Stream, begrenzt der Agent
  JDownloader auf ein Tempo (z. B. 16 Mbit/s) oder pausiert ihn. Fünf Minuten nach dem letzten Stream stellt er ihn wieder
  so ein wie vorher – auch nach einem Neustart des Servers. Was du in der Zwischenzeit von Hand änderst, bleibt; ein von
  Hand gesetztes Tempo-Limit ist auch das, was danach wieder gilt
- Einrichtung: In JDownloader unter **Einstellungen → Erweiterte Einstellungen** nach «Deprecated» suchen und die
  **Deprecated API** einschalten (die Einstellung «nur localhost» kann eingeschaltet bleiben – der Agent läuft auf
  demselben Rechner). Dann in Manelly unter **Server → JDownloader** über das Zahnrad «JDownloader einbinden» wählen; die Adresse
  ist meist `http://127.0.0.1:3128`

### Discs (DVDs in MKV, mit Agent ab 0.33.0)

Unter **Server → Discs** liest der Agent DVDs aus dem Laufwerk des Jellyfin-Servers und überführt sie ohne
Qualitätsverlust in MKV-Dateien – mit allen Ton- und Untertitelspuren und Kapiteln; das Bild wird nicht neu kodiert. Das
übernimmt **MakeMKV**, das einmal auf dem Jellyfin-Server installiert wird ([makemkv.com](https://www.makemkv.com/download/),
für DVDs gratis, auch nach der Testzeit; einmal starten und die Lizenz bestätigen). Der Agent findet `makemkvcon64.exe`
unter `C:\Program Files (x86)\MakeMKV` von selbst, sonst in `agent.json` unter `tools.makemkv` eintragen. Meldet
MakeMKV, seine Version sei zu alt (das tun die Beta-Versionen nach einigen Monaten), die neue Version darüber installieren.

- Die Seite hat vier Reiter: **Laufwerk** (das Laufwerk und die eingelegte Disc), **ISO-Images** (ab Agent 0.40.0, siehe
  unten), **Rips** (laufende und fertige; die Zahl am Reiter zählt die laufenden) und **Einstellungen**. Sie schaut alle paar Sekunden nach, **«Aktualisieren»** fragt
  das Laufwerk sofort neu ab, z. B. nach dem Einlegen einer Disc. Wird eine Disc von Hand gewechselt, verschwindet die
  Titelliste der alten. **«Disc lesen»** listet die Titel mit Länge, Kapiteln, Grösse,
  Bild sowie Ton- und Untertitelspuren (Titel unter einer Minute – Menüs, Trailer – lässt MakeMKV weg)
- **Eingelegte Disc automatisch lesen** (ab Agent 0.35.0, Reiter «Einstellungen», ab Werk eingeschaltet): Der Agent fragt
  das Laufwerk alle 15 Sekunden ab – bei offener Seite innert Sekunden – und liest eine neu eingelegte Disc von selbst,
  auch ohne dass Manelly offen ist. Gerippt wird dabei nichts; die Titel stehen bereit, wenn du die Seite öffnest. Jede
  Disc wird nur einmal gelesen, bis sie draussen ist; eine schon von Hand gelesene nicht nochmals
- Während des Lesens steht, was MakeMKV gerade tut, wie weit es ist und seit wann (ab Agent 0.34.0); **«Abbrechen»** hält
  es an. Die **Meldungen von MakeMKV** lassen sich aufklappen, Lesefehler stehen rot – eine zerkratzte Disc oder ein
  Kopierschutz mit vielen Schein-Titeln braucht lange. Nach 30 Minuten gibt der Agent auf und sagt, was MakeMKV zuletzt
  meldete. Beim Rippen gibt es die Meldungen ebenso
- **Film oder Serie** erkennt Manelly selbst: Bei einem Film ist der Hauptfilm (der längste Titel) angekreuzt, bei einer
  Serien-DVD sind es die Folgen – Titel ähnlicher Länge, ohne den «Alle abspielen»-Titel. Der Name kommt aus dem Namen
  der Disc («FINDET_NEMO» → «Findet Nemo», «DARK_S2_D1» → Serie «Dark», Staffel 2). Filme heissen dann
  `Name.mkv` (am besten mit Jahr, z. B. «Findet Nemo (2003)»), Folgen `Name S02E05.mkv` ab der angegebenen ersten Folge;
  jeder Dateiname lässt sich noch ändern
- **Schon in der Mediathek?** Zum Namen sucht Manelly im Medienindex nach dem Film bzw. der Serie und zeigt Treffer mit
  Jahr, Auflösung und Anzahl Folgen – mit Link in die Medien
- **Spuren wählen** (ab Agent 0.41.0): Titel mit mehreren Spuren klappen mit **«Spuren wählen»** auf und zeigen ihre Ton-
  und Untertitelspuren zum Ankreuzen; die Zeile nennt danach nur die Spuren, die bleiben. Titel mit denselben Spuren –
  die Folgen einer Serien-Disc – teilen sich die Auswahl. Vorgewählt sind die Sprache der
  ersten Tonspur und Deutsch (bzw. die Sprache aus «Tonspur nach dem Rippen»), jeweils in der **besten Tonqualität**:
  verlustfrei (TrueHD, DTS-HD MA, PCM) vor verlustbehaftet, dann mehr Kanäle, dann das bessere Format – also DTS 5.1
  vor Dolby Digital 5.1 vor Stereo; Kommentarspuren bleiben so meist draussen. Bei den Untertiteln die ersten und die
  deutschen. «Vorschlag» und «Alle» setzen die Auswahl zurück. Nach dem Rippen nimmt der Agent die abgewählten Spuren
  mit mkvmerge heraus, ohne etwas neu zu kodieren – im selben Durchgang, in dem er die Tonspur als Standard setzt
- **«Rippen»** schreibt die gewählten Titel in einen neuen Ordner im **Entpack-Ordner** (bei Serien «Name S02»); die Seite
  wechselt dabei zum Reiter **Rips** mit Fortschritt, Tempo und Restzeit; danach wirft der Agent die Disc aus (abschaltbar). Die Dateien erscheinen unter
  **Server → Extracted** und kommen von dort mit «Move to Library» in die Mediathek. Der Agent prüft vorher den
  Platz und überschreibt nichts; ein Neustart des Agents fragt nach, solange gerippt wird. Eine gerippte Disc, die im
  Laufwerk bleibt, nimmt der Agent nicht nochmals – auch nach einem Neustart nicht (ab Agent 0.37.0)
- **Automatisch rippen** (Reiter «Einstellungen»): Eine eingelegte DVD liest der Agent selbst, rippt den Hauptfilm in
  einen Ordner mit dem Namen der Disc und wirft sie aus – auch ohne dass Manelly offen ist; Disc nach Disc einlegen
  genügt. Serien-DVDs besser von Hand. Eine Disc, die schon gerippt wurde, lässt der automatische Modus aus (ab Agent
  0.39.0): Der Agent merkt sich jede gerippte Disc an ihrem Namen und Länge, Grösse und Kapiteln ihrer Titel – auch
  ausgeworfen und über Neustarts hinweg, etwa wenn ein nächtlicher Neustart des Servers die Lade wieder einzieht. Die
  Laufwerkskarte sagt dann, wann und wohin sie gerippt wurde; von Hand lässt sie sich trotzdem nochmals rippen. Mit
  **«Im automatischen Modus nur die vorgeschlagenen Spuren behalten»** (ab Agent 0.41.0) behält er nur die Spuren, die
  beim Rippen von Hand vorgewählt wären
- **Tonspur nach dem Rippen** (ab Agent 0.38.0, Reiter «Einstellungen», ab Werk Deutsch und an erster Stelle): MakeMKV
  markiert die erste Tonspur als Standard – oft die englische –, und Jellyfin spielt dann Englisch. Nach jedem Titel
  macht der Agent die gewählte Sprache zum Standard und setzt sie auf Wunsch an die erste Stelle (siehe
  [Medien](#medien)); braucht MKVToolNix, das für die Konvertierungen ohnehin installiert ist. Klappt es nicht, bleibt
  der Rip und die Liste nennt den Grund
- **ISO-Images** (ab Agent 0.40.0): Unter Einstellungen den **ISO-Ordner** auf dem Jellyfin-Server angeben, z. B.
  `D:\ISOs` – der Agent prüft, dass es ihn gibt. Der Reiter «ISO-Images» listet die `.iso`-Dateien darin und in den
  Ordnern direkt darin (tiefer schaut der Agent nicht, und nur, solange der Reiter offen ist), mit Grösse und Datum.
  **«Einlesen»** liest ein Image wie eine Disc im Laufwerk; danach geht alles gleich: Titel wählen, Namen geben, Blick
  in die Mediathek, «Rippen» in den Entpack-Ordner, Tonspur danach. Ausgeworfen wird nichts, und das Image bleibt
  liegen. Jede Karte ist auf eine Zeile eingeklappt, bis «Details» sie aufklappt: «2 Titel gelesen, der längste 1:58:32
  (25 GB)», «Lesen fehlgeschlagen» – oder, wenn sich der Agent das Image als gerippt merkt, «Gerippt am … nach «…»» (ab
  Agent 0.42.0 auch ohne es neu zu lesen). «Einlesen» klappt die Karte auf; was MakeMKV beim Lesen meldete, steht
  darunter. Ergeben die Titel zusammen weniger als 40 % des Images, warnt die Karte: Dann sieht MakeMKV den Hauptfilm
  wohl nicht, etwa weil das Image unvollständig oder ohne UDF erstellt ist und Dateien über 4 GB fehlen. Der
  Papierkorb-Knopf **löscht** ein Image nach einer Rückfrage endgültig (ab Agent 0.42.0) – nicht, solange es gelesen
  oder gerippt wird; ein Unterordner, der dabei leer wird, geht mit. Ein **entschlüsseltes** Image liest MakeMKV immer; ein
  verschlüsseltes (1:1-Kopie einer UHD-Blu-ray) nur, wenn MakeMKV den Schlüssel der Disc kennt, z. B. aus einer
  Schlüsseldatei `KEYDB.cfg` in seinem Datenordner – sonst steht die Meldung von MakeMKV bei der Karte. Findet
  MakeMKV gar keine Titel, zeigt die Karte, was MakeMKV meldete (ab Agent 0.40.1 als Fehler), und je nach Meldung, was
  hilft: bei «Evaluation period has expired» der aktuelle Beta-Schlüssel aus dem MakeMKV-Forum (in MakeMKV unter Hilfe →
  Registrieren), bei «version is too old» eine neue Version. Stürzt MakeMKV ab (unter Windows Exit-Code 3221225477,
  ab Agent 0.40.2 «MakeMKV ist abgestürzt»), liegt es an MakeMKV selbst – oft hilft eine andere Version; zur Probe das
  Image in MakeMKV selbst öffnen. Dolby Vision Profil 7 einer UHD lässt sich danach unter Extracted in Profil 8.1
  konvertieren
- Kopien eigener Discs für den Eigengebrauch sind in der Schweiz erlaubt; die Entschlüsselung übernimmt MakeMKV.
  Blu-rays kann MakeMKV auch (mit Beta-Schlüssel oder Lizenz), UHD-Blu-rays nur mit einem «LibreDrive»-Laufwerk
  oder als Image mit bekanntem Schlüssel

### Extracted (Entpack-Ordner, mit Agent)

Unter **Server → Extracted** (ab Agent 0.26.0) steht, was im **Entpack-Ordner** des Jellyfin-Servers liegt – von
JDownloader entpackt oder von [Discs](#discs-dvds-in-mkv-mit-agent-ab-0330) gerippt –, das Neueste zuoberst, mit
Grösse, Anzahl Dateien und Zeitpunkt; Ordner klappen auf und zeigen ihren Inhalt (Filme, Untertitel, Samples …). Den
Entpack-Ordner legst du in den JDownloader-Einstellungen fest (Zahnrad unter Server → JDownloader; so wie beim
Archiv-Entpacker von JDownloader eingestellt, z. B. `D:\Downloads\Entpackt` oder `\\NAS\Downloads\Entpackt`). Der Agent
liest nur diesen Ordner, jede Minute neu.

- **Dolby Vision** (ab Agent 0.31.0): Videodateien zeigen ihr Profil – «DV P7» hervorgehoben, «DV P8.1» und andere
  schlicht. Der Agent liest dafür mit ffprobe nur den Kopf jeder Datei, einmal pro Datei (neu erst, wenn sie sich
  ändert). Bei Profil 7 konvertiert **«In Profil 8.1 konvertieren»** die Datei, bevor sie in die Mediathek kommt: Die
  neue Datei ersetzt das Original im Entpack-Ordner; das Original kommt beim Konvertieren im Arbeitsordner unter
  Konvertierungen → Backups, sonst in den Ordner `.manelly-backup` neben der Datei. Im Arbeitsordner kopiert der Agent
  ein Original aus dem Entpack-Ordner nicht (ab Agent 0.44.0): Liegen beide auf derselben Platte, bekommt es dort einen
  zweiten Namen (einen Hardlink) – im Nu und ohne Platz zu brauchen. Die Datei bleibt dabei in Extracted stehen, und
  scheitert die Konvertierung, ist nichts verloren. Auf einer anderen Platte wird es wie ein Original aus der Mediathek
  kopiert (Jellyfin ignoriert ihn, beim
  Verschieben des Ordners kommt er aber mit – vorher löschen). Wie im Medien-Dialog wählst du «Wo konvertieren» und
  «Wann» (sofort oder nach Zeitplan). Solange die Konvertierung wartet oder läuft, steht ihr Stand bei der Datei, und
  Verschieben und Löschen der Datei (oder ihres Ordners) lehnt der Agent ab; danach liest er die Datei neu ein.
- **Move to Library** (ab Agent 0.27.0): Ordner und Dateien ankreuzen (ein angekreuzter Ordner nimmt alles darin mit),
  dann im Dialog die Mediathek wählen – jede mit ihrem Ordner aus Jellyfin dahinter. Bei einer Serien-Mediathek folgt
  die **Serie** (aus Jellyfin, mit dem Ordner, in dem Jellyfin sie führt; vorgeschlagen nach dem Namen, z. B. «The
  Expanse S06» → The Expanse) und, wenn die Serie Staffelordner hat, die **Staffel** (für einzelne Folgen wie «S05E11»
  schlägt Manelly die passende vor). Für eine **neue Serie** gibst du den Namen des Serienordners an (ab Agent 0.28.0;
  vorgeschlagen aus dem Namen, z. B. «Dark.2017.S01.German.1080p» → «Dark (2017)»): Der Agent legt ihn in der
  Mediathek an und verschiebt die Einträge hinein. Gibt es die Serie in Jellyfin schon, weist der Dialog darauf hin.
  Mit einem älteren Agent kommt der Ordner als neue Serie direkt in die Mediathek. Unten steht der Zielordner. Bei
  einer bestehenden Serie gibt es zusätzlich **«Verschieben & scannen»**: Ist das Verschieben fertig, lässt Manelly
  Jellyfin genau diese Serie oder Staffel scannen – der Manelly-Server wartet darauf, auch wenn der Browser zu ist,
  und die Liste zeigt, ob der Scan lief. Als Ziel taugen nur Ordner, die Jellyfin selbst nennt. Auf derselben Platte
  ist das ein Umbenennen und sofort fertig; sonst kopiert der Agent im Hintergrund (mit Fortschritt und Tempo, so
  schnell, wie das Kopier-Limit der Konvertierungen es während Streams erlaubt) und löscht erst danach im
  Entpack-Ordner. Was es am Ziel schon gibt, bleibt unangetastet und wird gemeldet. Jellyfin erfährt gleich von den
  neuen Ordnern. Ein Neustart des Agents fragt nach, solange etwas verschoben wird.
- **Schon verschoben** (ab Agent 0.43.0): Der Agent merkt sich alles, was er aus dem Entpack-Ordner verschoben hat –
  auch über Neustarts. Taucht ein Eintrag mit demselben Namen wieder auf (z. B. von JDownloader nochmals entpackt) oder
  blieb er liegen, weil eine Datei noch offen war, steht bei ihm **«schon nach Filme»**; wurde etwas aus einem Ordner
  verschoben (etwa sein ISO in den ISO-Ordner), **«teils nach ISOs»**. Mit der Maus darauf stehen Datum und Ziel – der
  Rest lässt sich dann meist löschen. Eine Kopie auf eine andere Platte, deren Quelle sich nicht löschen liess, zählt als
  verschoben; die Liste sagt, warum der Eintrag noch da ist
- **Löschen** (ab Agent 0.30.0) löscht die angekreuzten Einträge – Ordner samt Inhalt – nach einer Rückfrage mit der
  Liste und der Grösse endgültig, ohne Papierkorb. Der Agent löscht nur im Entpack-Ordner und nichts, was gerade
  verschoben oder konvertiert wird; was nicht ging, nennt der Dialog mit dem Grund.
- **Umbenennen** (ab Agent 0.36.0): Der Stift neben einem Ordner oder einer Datei gibt ihr einen neuen Namen, an
  derselben Stelle – etwa «Dune.Part.One.2021.German.DL.2160p» → «Dune - Part One (2021)», damit Jellyfin den Film
  erkennt. Eine Datei behält ihre Endung, und der Agent überschreibt nichts. Was gerade verschoben oder konvertiert
  wird, behält seinen Namen; eine Datei, die noch offen ist (abgespielt oder noch entpackt), lässt Windows nicht
  umbenennen.
- **Tonspur** (ab Agent 0.38.0): macht in den angekreuzten MKV-Dateien – bei Ordnern in allen darin – eine Sprache zur
  Standard-Tonspur und auf Wunsch zur ersten, wie in den [Medien](#medien) beschrieben. Der Dialog zeigt den Fortschritt
  und für jede Datei, was geschah; schliesst du ihn, läuft es im Hintergrund weiter
- **ISO-Images** (ab Agent 0.40.0): Liegen im Entpack-Ordner ISO-Images – auf jeder Ebene, etwa aus einem Download –,
  zeigt ein Hinweis, wie viele und wie gross. **«Alle in den ISO-Ordner»** verschiebt sie in den ISO-Ordner aus den
  Disc-Einstellungen, von wo [Discs](#discs-dvds-in-mkv-mit-agent-ab-0330) sie rippt; der Rest des Downloads bleibt. Das
  läuft wie Move to Library (auf derselben Platte sofort, sonst kopiert der Agent im Hintergrund). Ein Image, das eben
  noch geschrieben wurde (JDownloader entpackt es vielleicht noch), bleibt liegen, bis es eine Minute ruht
- **Spuren** (ab Agent 0.41.0): zeigt die Ton- und Untertitelspuren der angekreuzten MKV-Dateien (bei Ordnern aller
  darin) und nimmt die abgewählten heraus – vorgewählt wie beim Rippen (erste Tonspur und Deutsch, jeweils in der
  besten Tonqualität; die ersten und die deutschen Untertitel). Dateien mit denselben Spuren, etwa die Folgen einer
  Staffel, teilen sich eine Auswahl. Der Agent schreibt jede Datei mit mkvmerge neu, ohne neu zu kodieren, und setzt
  dabei die Tonspur aus den Disc-Einstellungen als Standard; das läuft im Hintergrund, mindestens eine Tonspur bleibt
- **Check for Samples** sucht im ganzen Entpack-Ordner nach Dateien mit «sample» im Namen und zeigt sie mit Ordner und
  Grösse; angekreuzt sind alle bis 1 GB (grössere sind selten ein Sample). Nach der Kontrolle löscht «Samples löschen»
  die angekreuzten – nur Dateien mit «sample» im Namen – und einen Sample-Ordner, der dabei leer wird

### Troubleshooting (Aufzeichnung, mit Agent)

Was lief auf dem Server, als es ruckelte? Unter **Troubleshooting** zeichnet der Agent auf Wunsch rund um die Uhr auf und
Manelly zeigt den Verlauf – das Dashboard bleibt dabei schlank wie bisher:

- **Aufzeichnung starten** auf der Seite Troubleshooting; die Aufbewahrung ist wählbar (7 Tage bis 1 Jahr, ältere Tage
  löscht der Agent selbst). Ein Tag braucht etwa 1 MB im Ordner `agent\data\history`
- Alle 15 Sekunden: **CPU** und **GPU** (gesamt und die Anteile von Jellyfins FFmpeg und der Konvertierung), die gewählten
  **Netzwerkschnittstellen** (Senden und Empfangen) und die Zahl der **Streams** und Transcodes
- Jeder **Stream** mit Start, Ende und jedem Wechsel dazwischen: wer mit welchem Client und Gerät was abgespielt hat,
  wie (Direct Play, Remux, Direct Stream, Transcode) und – bei einem Transcode – **warum**, mit Quelle und Ziel
  (z. B. «HEVC 4K Dolby Vision · TrueHD 7.1 → H.264 1080p · AAC Stereo»)
- Zeitraum von 1 Stunde bis 30 Tage, frei verschiebbar; ein Fadenkreuz zeigt in allen Diagrammen die Werte zur selben
  Zeit. Streams erscheinen als Balken über den Diagrammen und als gestrichelte Linien darin; ein Klick markiert die Zeit
  des Streams überall, «Ausschnitt zeigen» zoomt darauf
- Lief der Agent nicht (Neustart, ausgeschaltet), bleibt eine **Lücke**. Ein Stream, der in dieser Zeit endete, endet in
  der Aufzeichnung, als der Agent ihn zuletzt sah
- Solange nur aufgezeichnet wird und niemand zuschaut, misst der Agent CPU und GPU alle 10 statt alle 3 Sekunden – die
  Messung kostet unter Windows selbst etwas Leistung

### Allgemein

- Hell- und Dunkelmodus (folgt dem System, umschaltbar)
- Hauptmenü links lässt sich zu einer schmalen Icon-Leiste einklappen
- **Links** im Menü: eigene Links zu Wissenssammlungen ausserhalb von Manelly (Dokumentationen, Wikis, Foren). Das kleine
  **«+»** neben «Links» erfasst einen neuen mit Name, Beschreibung und Zieladresse; die Beschreibung erscheint, wenn die
  Maus auf dem Link ruht, und ein Klick öffnet die Seite in einem neuen Tab. Ohne `https://` ergänzt Manelly es; andere
  Adressen als http und https nimmt es nicht an. Der Stift neben einem Link ändert oder löscht ihn. Die Links liegen
  auf dem Manelly-Server (`links.json` im Datenordner) und sind so in jedem Browser dieselben
- Jellyfin-Verbindung (Adresse und API-Schlüssel) direkt in der Oberfläche einrichten – Manelly testet sie vor dem Speichern
- Verständliche Fehlerhinweise, wenn Jellyfin nicht erreichbar ist oder der API-Schlüssel nicht stimmt

Geplant: weiteres Server-Management (Bibliotheken, geplante Aufgaben, Benutzer) und mehr Troubleshooting (Logs).

## Schnellstart auf dem Mac

Im Manelly-Ordner:

```bash
./scripts/start-mac.sh
```

Das Skript installiert bei Bedarf Node.js 22 über [Homebrew](https://brew.sh) (und bietet an, Homebrew selbst zu
installieren, falls es fehlt), installiert die Abhängigkeiten, baut Manelly, startet es und öffnet
<http://localhost:3000> im Browser. Dort richtest du beim ersten Start die Verbindung zu Jellyfin ein. Beenden mit
`Ctrl+C`, ein anderer Port mit `PORT=3001 ./scripts/start-mac.sh`.

Update: in Manelly unter **Einstellungen → Updates** «Aktualisieren & neu starten» oder «Alles aktualisieren» (siehe
[Manelly aktualisieren](#manelly-aktualisieren)), oder von Hand `git pull` und das Skript erneut starten. Die
Einstellungen liegen in `data/` und bleiben erhalten.

Ohne Terminal, als App im Ordner «Programme»: siehe [Als Programm installieren (macOS)](#als-programm-installieren-macos).

## Schnellstart unter Windows

Im Manelly-Ordner `scripts\start-windows.cmd` doppelklicken oder in PowerShell ausführen:

```powershell
.\scripts\start-windows.ps1
```

Das Skript installiert bei Bedarf Node.js (LTS) mit `winget` (in Windows 10 und 11 über den «App Installer» enthalten;
Windows fragt dabei eventuell nach Administratorrechten), installiert die Abhängigkeiten, baut Manelly, startet es und
öffnet <http://localhost:3000> im Browser. Beenden mit `Ctrl+C`, ein anderer Port mit
`.\scripts\start-windows.ps1 -Port 3001` (oder `scripts\start-windows.cmd -Port 3001`).

- Blockiert PowerShell das Skript («Die Ausführung von Skripts ist auf diesem System deaktiviert»), `start-windows.cmd`
  verwenden – es erlaubt die Ausführung nur für dieses eine Skript.
- Fehlt `winget`, Node.js (LTS) von <https://nodejs.org> installieren und das Skript erneut starten.
- Ist Node.js installiert, aber `node` wird nicht gefunden (Ordner fehlt im PATH, oder bei nvm-windows fehlt die
  Verknüpfung), findet das Skript die Installation selbst und trägt den Ordner für deinen Benutzer wieder in den PATH ein.
- Beim ersten Start fragt die Windows-Firewall eventuell, ob Node.js Netzwerkzugriff erhält. Für den Zugriff von anderen
  Geräten zulassen; nur auf diesem PC funktioniert Manelly auch ohne.

Update: in Manelly unter **Einstellungen → Updates** «Aktualisieren & neu starten» oder «Alles aktualisieren» (siehe
[Manelly aktualisieren](#manelly-aktualisieren)), oder von Hand `git pull` und das Skript erneut starten. Die
Einstellungen liegen in `data\` und bleiben erhalten.

## Als Programm installieren (Windows)

Statt im Konsolenfenster läuft Manelly auf Windows auch als Programm mit einem Symbol auf dem Desktop. Im Manelly-Ordner
(aus `git clone`) `scripts\install-windows.cmd` doppelklicken. Der Installer

- richtet Node.js und Git mit `winget` ein (Git braucht Manelly für seine Updates),
- kopiert Manelly nach `%LOCALAPPDATA%\Programs\Manelly` (ohne Administratorrechte; ist Manelly schon aus diesem Ordner
  gelaufen, kommen seine Einstellungen aus `data\` mit), installiert die Abhängigkeiten und baut es,
- legt das Symbol **«Manelly»** auf den Desktop und ins Startmenü, dazu **«Manelly beenden»**,
- trägt Manelly unter **Einstellungen → Apps** ein, wo es sich wie jedes Programm deinstallieren lässt, und startet es.

Ist alles gut gegangen, schliesst sich das Fenster des Installers von selbst und Manelly öffnet sich im Browser; nach
einem Fehler bleibt es offen, damit sich die Meldung lesen lässt.

**Das Symbol** öffnet <http://localhost:3000> im Browser. Läuft Manelly noch nicht, startet das Symbol es zuerst – im
Hintergrund, ohne Konsolenfenster. Solange es startet, zeigt ein kleines Fenster «Manelly wird gestartet …» und die
letzte Meldung von Manelly; sobald es antwortet, schliesst sich das Fenster und der Browser öffnet sich. Startet
Manelly nicht (Port belegt, Node.js fehlt, Fehler beim Start, keine Antwort nach 90 Sekunden), sagt das Fenster warum
und öffnet auf Wunsch das Log. Ein zweiter Klick öffnet nur noch den Browser. Was Manelly im Hintergrund meldet, steht
in `data\manelly.log` und `manelly-error.log` (der vorherige Start in `….log.1`), was beim Starten geschah in
`data\manelly-start.log`. Neu starten und aktualisieren unter Einstellungen → Updates geht wie gewohnt. **«Manelly beenden»**
im Startmenü beendet es.

- Anderer Port: `scripts\install-windows.cmd -Port 3001` (steht danach als `PORT=3001` in der `.env` des Programmordners).
- `-InPlace` lässt den heruntergeladenen Ordner selbst den Programmordner sein, statt ihn zu kopieren.
- Den Installer nochmals ausführen aktualisiert die Installation aus diesem Ordner; ihre Einstellungen bleiben.
- **Deinstallieren** (Einstellungen → Apps → Manelly, oder `-Uninstall`) entfernt Symbol, Startmenü, den Eintrag und das
  Programm; die Einstellungen in `data\` bleiben, falls Manelly zurückkommt. Mit `-InPlace` bleibt der Ordner ganz.

## Als Programm installieren (macOS)

Auch auf dem Mac läuft Manelly ohne Terminal, als App mit eigenem Symbol. Im Manelly-Ordner (aus `git clone`)
`scripts/install-mac.command` im Finder doppelklicken (es öffnet sich im Terminal) oder im Terminal ausführen:

```bash
./scripts/install-mac.sh
```

Der Installer

- richtet Node.js 22 über [Homebrew](https://brew.sh) ein (wie `start-mac.sh`) und prüft Git, das Manelly für seine
  Updates braucht – fehlt es, bietet macOS die Befehlszeilenwerkzeuge an, die es mitbringen,
- kopiert Manelly nach `~/Library/Application Support/Manelly` (ist Manelly schon aus diesem Ordner gelaufen, kommen
  seine Einstellungen aus `data/` mit), installiert die Abhängigkeiten und baut es,
- legt die Apps **«Manelly»** und **«Manelly beenden»** in den Ordner «Programme» (ohne Schreibrecht dort in den
  eigenen, `~/Applications`), wo sie auch Launchpad und Spotlight finden,
- zeigt «Manelly» im Finder – von dort lässt es sich ins Dock ziehen – und startet es.

**Die App «Manelly»** öffnet <http://localhost:3000> im Browser. Läuft Manelly noch nicht, startet die App es zuerst –
im Hintergrund, ohne Terminal. Solange es startet, zeigt ein kleines Fenster «Manelly wird gestartet …» und die letzte
Meldung von Manelly; sobald es antwortet, öffnet sich der Browser. Mit «Stoppen» schliesst sich nur das Fenster,
Manelly startet weiter; ein neuer Klick wartet auf diesen Start. Startet Manelly nicht (Port belegt, Node.js fehlt,
Fehler beim Start, keine Antwort nach 90 Sekunden), sagt ein Fenster warum und zeigt auf Wunsch das Log. Was Manelly im
Hintergrund meldet, steht in `data/manelly.log` und `manelly-error.log` (der vorherige Start in `….log.1`), was beim
Starten geschah in `data/manelly-start.log`. Neu starten und aktualisieren unter Einstellungen → Updates geht wie
gewohnt. **«Manelly beenden»** beendet es.

- Beim ersten Start fragt macOS eventuell, ob «Manelly» Geräte im lokalen Netzwerk finden darf: erlauben, sonst
  erreicht Manelly Jellyfin und den Agent nicht. Nachträglich unter Systemeinstellungen → Datenschutz & Sicherheit →
  Lokales Netzwerk.
- Anderer Port: `./scripts/install-mac.sh --port 3001` (steht danach als `PORT=3001` in der `.env` des Programmordners).
- `--in-place` lässt den heruntergeladenen Ordner selbst den Programmordner sein, statt ihn zu kopieren.
- Den Installer nochmals ausführen aktualisiert die Installation und die beiden Apps aus diesem Ordner; die
  Einstellungen bleiben.
- **Deinstallieren:** `./scripts/install-mac.sh --uninstall` beendet Manelly und entfernt die beiden Apps und das
  Programm; die Einstellungen in `data/` bleiben, falls Manelly zurückkommt. Mit `--in-place` bleibt der Ordner ganz.
  Wer nur die Apps in den Papierkorb legt, löscht das Programm in `~/Library/Application Support/Manelly` von Hand
  (Finder → Gehe zu → Gehe zum Ordner …).

## Manelly aktualisieren

Läuft Manelly über `scripts/start-mac.sh`, `scripts\start-windows.cmd`, das Desktop-Symbol unter Windows
([Als Programm installieren](#als-programm-installieren-windows)) oder die App auf dem Mac
([macOS](#als-programm-installieren-macos)), aktualisiert es sich unter
**Einstellungen → Updates** (unten links im Menü) selbst. **«Alles aktualisieren»** zuoberst aktualisiert Manelly und
den Agent gleichzeitig; jeder für sich geht mit seinem eigenen «Aktualisieren & neu starten»:

1. **Neuere Version suchen** (`git fetch`): Gibt es keine, bleibt alles, wie es ist – kein Neustart.
2. **Änderungen holen** (`git pull`), **Abhängigkeiten installieren** (`npm ci`, nur wenn sie sich geändert haben) und
   **bauen** – währenddessen läuft Manelly weiter.
3. **Neu starten:** Manelly beendet sich, das Start-Skript startet es gleich wieder, und die Seite lädt neu.

Die Seite zeigt jeden Schritt, auch nach einem Neuladen. Solange Manelly neu startet, zeigen alle Seiten den letzten
Stand statt Fehlermeldungen; danach das Ergebnis. Klappt ein Schritt nicht (z. B. eigene Änderungen im Ordner, die
`git pull` verhindern), läuft die bisherige Version weiter, und die Seite sagt, woran es lag. «Neu starten» allein
startet Manelly neu, ohne zu aktualisieren. Das Start-Skript muss dafür weiterlaufen; mit `Ctrl+C` beendest du Manelly
wie bisher. In Docker oder mit `npm start` geht das nicht – dort `git pull` und neu starten bzw.
`docker compose up -d --build`.

## Agent auf dem Jellyfin-Server (Windows)

Nötig für die [Konvertierungen](#konvertierungen-mit-agent), die [Aufzeichnung](#troubleshooting-aufzeichnung-mit-agent),
die Auslastung von CPU, GPU und Netzwerk und für [JDownloader](#downloads-jdownloader-mit-agent). Auf dem Windows-PC, auf
dem Jellyfin läuft:

1. Manelly herunterladen (`git clone https://github.com/vb-roughus/Manelly.git`) und im Manelly-Ordner eine
   PowerShell **als Administrator** öffnen, dann den Agent mit Autostart einrichten:

   ```powershell
   .\scripts\start-agent.ps1 -Install
   ```

   Das Skript installiert bei Bedarf Node.js und MKVToolNix mit `winget`, lädt
   [dovi_tool](https://github.com/quietvoid/dovi_tool) (feste Version, Prüfsumme wird kontrolliert) nach `agent\tools`,
   verwendet das ffmpeg von Jellyfin, baut den Agent, gibt Port 8790 in der Windows-Firewall (privates Netzwerk) frei und
   richtet den Autostart ein: Der Agent startet **mit Windows, ohne dass sich jemand anmelden muss** (z. B. nach einem
   nächtlichen Neustart), unsichtbar unter deinem Benutzer. Ohne Administratorrechte startet er erst bei deiner Anmeldung.
   Ohne `-Install` läuft der Agent einfach in diesem Fenster.

   Liegen die Medien auf einem **Netzlaufwerk** (`Z:`) oder einer **Netzwerkfreigabe** (`\\nas\filme`), hat der
   Autostart ohne Anmeldung keine Anmeldedaten fürs Netzwerk (die Konvertierung meldet dann «nicht erreichbar» bzw.
   «Kein Zugriff»), und verbundene Laufwerksbuchstaben gibt es ohne Anmeldung auch nicht. Der Agent verbindet deshalb
   die Netzlaufwerke, die Windows für dich gespeichert hat, selbst wieder, sobald eine Konvertierung sie braucht (und
   gleich beim Start). Die Anmeldung dafür gibst du in Manelly unter **Server → Agent** bei den **Netzlaufwerken** an
   (ab Agent 0.16.0): «Anmeldedaten hinterlegen» beim NAS, Benutzername und Passwort **des NAS** eintragen, «Speichern &
   verbinden». Manelly reicht beides nur an den Agent weiter und speichert nichts davon; der Agent speichert das
   Passwort mit Windows DPAPI verschlüsselt (nur auf diesem Rechner lesbar) und verbindet damit die Laufwerke und
   Freigaben dieses NAS – auch im Autostart ohne Anmeldung. Dort steht auch, welche Laufwerke er erreicht und warum
   nicht. Das Passwort reist dabei wie der Agent-Schlüssel unverschlüsselt durchs Heimnetz (HTTP).

   Früher half `.\scripts\start-agent.ps1 -Install -StorePassword` (Windows-Passwort in der Aufgabenplanung); das
   klappt nicht überall, weil Windows die gespeicherten Netzwerk-Anmeldedaten einem Autostart nicht immer gibt. Der
   Agent läuft so oder so als dein normaler Benutzer, nicht als Administrator.
2. Das Skript zeigt **Adresse** und **Schlüssel** an. Beides in Manelly unter **Server → Agent** eintragen; Manelly
   zeigt dann, welche Werkzeuge gefunden wurden.

- Konfiguration in `agent\data\agent.json`: `port`, `token` (der Schlüssel), `tools` (Pfade, falls ein Werkzeug nicht
  gefunden wird; `-Install` trägt Werkzeuge ein, die nur über den PATH gefunden werden) und `roots` – eine Liste von Ordnern, auf die der Agent sich beschränken soll (leer: jeder Ordner, den
  Manelly nennt). Nach Änderungen den Agent neu starten.
- Netzwerk: Unter **Einstellungen → Netzwerk** die Schnittstellen wählen, die das Dashboard zeigen
  soll, und ihnen **Rollen** geben (ab Agent 0.19.0): **Streaming** (zu den Abspielgeräten), **Management** (Verwaltung,
  z. B. Manelly) und **Storage** (zum Speicher mit den Filmen, z. B. dem NAS – diese zeigt Manelly bei den Konvertierungen).
  Hat der Server nicht für alles eine eigene Schnittstelle, bekommt eine Schnittstelle mehrere Rollen. Auf Windows liest
  der Agent die Zähler von Windows über PowerShell (ein Prozess, solange gemessen wird), auf Linux aus `/sys/class/net`.
- Aufzeichnung: `agent\data\history`, eine Datei pro Tag und Art (Messwerte, Streams). Löschen geht auch auf der Seite
  Troubleshooting.
- Protokoll: `agent\data\agent.log`. Entfernen: `.\scripts\start-agent.ps1 -Uninstall` (als Administrator, wegen der
  Firewall-Regel).
- Neu starten und Aktualisieren fragen nach, wenn gerade eine Konvertierung oder ein Rip läuft (ab Agent 0.22.0 auch der
  Agent selbst): Ein Neustart unterbricht eine Konvertierung – danach macht sie weiter, eine Kopie dort, wo sie war, ein
  anderer Schritt von vorne – und bricht einen Rip ab. Ab Agent 0.37.0 gibt es dort **«Jetzt aktualisieren, danach neu
  starten»**: Der Agent holt und baut das Update sofort, startet aber nichts Neues mehr (keine Konvertierung, keinen Rip,
  kein Lesen) und startet erst neu, wenn fertig ist, was läuft – ein Rip samt Auswerfen der Disc, damit der neue Agent
  sie nicht wieder vorfindet und nochmals nimmt. Die Updates und die Glocke zeigen, worauf er wartet; die übrigen Seiten,
  auch der Fortschritt des Rips, laufen normal weiter. Dasselbe Warten gilt für alles, was erst startet, während ein
  Update baut
- Update: in Manelly unter **Einstellungen → Updates** «Aktualisieren & neu starten» beim Agent oder «Alles
  aktualisieren» (ab Agent 0.9.0). Ab Agent 0.11.0 sucht
  der Agent zuerst eine neuere Version und startet nur neu, wenn es eine gibt; `git pull`, falls nötig `npm ci`, und den
  Build erledigt er, während er weiterläuft, und meldet dabei jeden Schritt. Neu starten lässt ihn danach
  `scripts\run-agent.ps1`, unter dem er läuft (ältere Agents aktualisiert dieses Skript nach dem Beenden). Scheitert
  ein Schritt, läuft die bisherige Version weiter; das Ergebnis steht auf derselben Seite und in `agent\data\agent.log`.
  Solange der Agent neu startet, zeigt Manelly auf allen Seiten den letzten Stand und **keine Fehlermeldungen** des
  Agents; die **Glocke** oben rechts dreht sich und nennt den Schritt. Erst wenn er zurück ist – oder nach 2 Minuten
  (beim Aktualisieren nach 10) nicht –, kommt das Ergebnis in die Glocke. «Nicht mehr warten» beendet das Warten vorher.
  Ältere Agents (und Änderungen am Installationsskript) brauchen einmal `git pull` und `.\scripts\start-agent.ps1 -Install`
  (als Administrator). Das Skript beendet den laufenden Agent – auch eine ältere Version – und startet den neuen; es
  meldet erst Erfolg, wenn die neue Version antwortet. Bleibt der Port belegt, nennt es das Programm, das ihn hält. Eine
  laufende Konvertierung wird dabei unterbrochen und macht danach weiter.
- Der Agent ist **kein Dienst**: Im Task-Manager steht er unter «Details» als `node.exe` (gestartet von einer
  `powershell.exe` mit `run-agent.ps1`); der Autostart ist die Aufgabe «Manelly Agent» in der Aufgabenplanung. Unter
  **Server → Agent** zeigt Manelly Version, Prozess-ID und Startzeit und kann ihn **beenden** (ab Agent 0.7.0). Wieder starten: Windows neu starten, `Start-ScheduledTask -TaskName 'Manelly
  Agent'` (als Administrator) oder das Skript mit `-Install`.

## Schnellstart mit Docker

1. Starten:

   ```bash
   docker compose up -d --build
   ```

2. <http://localhost:3000> öffnen.
3. In Jellyfin unter **Dashboard → API-Schlüssel** einen neuen Schlüssel erstellen (z. B. «Manelly»).
4. Server-Adresse und Schlüssel im Einrichtungsformular eintragen. Später lässt sich beides unter **Einstellungen →
   Jellyfin-Verbindung** ändern.

Die Einstellungen liegen im Docker-Volume `manelly-data` und bleiben bei Updates erhalten.

> **Tipp:** Die Server-Adresse muss aus dem Container heraus erreichbar sein. `localhost` zeigt dort auf den Container
> selbst – verwende die IP-Adresse des Hosts (z. B. `http://192.168.1.10:8096`) oder, wenn beide Container im selben
> Docker-Netzwerk laufen, den Container-Namen (z. B. `http://jellyfin:8096`). Läuft Jellyfin direkt auf demselben Mac
> oder Windows-PC, funktioniert `http://host.docker.internal:8096`.

### Wenn `docker compose` fehlt

Meldet Docker `unknown shorthand flag: 'd' in -d`, ist das Compose-Plugin nicht installiert (`docker compose version`
prüft das). Entweder Docker Desktop installieren bzw. aktualisieren – es bringt Compose mit –, oder bei einer
Homebrew-Installation `brew install docker-compose` ausführen und den Hinweis von Homebrew zu `cliPluginsExtraDirs` in
`~/.docker/config.json` übernehmen.

Es geht auch ganz ohne Compose:

```bash
docker build -t manelly .
docker run -d --name manelly --restart unless-stopped -p 3000:3000 -v manelly-data:/data manelly
```

Update später: `git pull`, dann `docker rm -f manelly` und die beiden Befehle erneut ausführen.

## Ohne Docker

Voraussetzung: Node.js 22.12 oder neuer.

```bash
npm ci
npm run build
npm start              # dann http://localhost:3000 öffnen und die Verbindung einrichten
```

## Entwicklung

```bash
npm install
npm run dev
```

- Frontend mit Hot Reload: <http://localhost:5173>
- API-Server: <http://localhost:3000> (Vite leitet `/api` dorthin weiter)

| Befehl              | Zweck                                   |
| ------------------- | --------------------------------------- |
| `npm run dev`       | Server und Frontend im Watch-Modus      |
| `npm run build`     | Produktions-Build von Frontend, Server und Agent |
| `npm start`         | Gebauten Server starten (liest `.env`)  |
| `npm test`          | Tests (Vitest)                          |
| `npm run typecheck` | TypeScript-Prüfung aller Pakete         |

## Konfiguration

Die Jellyfin-Verbindung richtest du in der Oberfläche ein. Manelly speichert sie in `DATA_DIR/settings.json` (nur für
den Besitzer lesbar). Der API-Schlüssel wird nie an den Browser zurückgegeben; angezeigt werden nur die letzten Zeichen.

Optional lässt sich alles über Umgebungsvariablen (oder eine `.env`-Datei, Vorlage: `.env.example`) vorgeben.
**In der Oberfläche gespeicherte Einstellungen haben Vorrang** vor `JELLYFIN_URL` und `JELLYFIN_API_KEY`.

| Variable           | Standard                    | Beschreibung                                               |
| ------------------ | --------------------------- | ---------------------------------------------------------- |
| `JELLYFIN_URL`     | –                           | Adresse des Jellyfin-Servers, z. B. `http://192.168.1.10:8096` |
| `JELLYFIN_API_KEY` | –                           | API-Schlüssel aus Jellyfin (Dashboard → API-Schlüssel)      |
| `DATA_DIR`         | `./data` (Docker: `/data`)  | Ordner für die gespeicherten Einstellungen                  |
| `PORT`             | `3000`                      | Port von Manelly                                            |
| `HOST`             | `0.0.0.0`                   | Netzwerk-Interface, auf dem Manelly lauscht                 |
| `LOG_LEVEL`        | `info`                      | `debug`, `info`, `warn`, `error`                            |

## Aufbau

```
shared/   API-Typen, die Server, Frontend und Agent gemeinsam nutzen
server/   Fastify-Server: spricht mit der Jellyfin-API und dem Agent, liefert das Frontend aus
web/      React-Frontend (Vite, Tailwind CSS, TanStack Query)
agent/    Agent für den Jellyfin-Server: konvertiert Dateien (ffmpeg, dovi_tool, mkvmerge), ohne Abhängigkeiten
extension/ Browser-Erweiterung (Chrome, Edge) für Click'n'Load auf anderen Rechnern; Manelly liefert sie als ZIP aus
```

Der Browser spricht nur mit dem Manelly-Server, nie direkt mit Jellyfin. Dadurch bleibt der API-Schlüssel auf dem
Server, und Jellyfin muss vom Browser aus nicht erreichbar sein (auch Cover-Bilder werden durchgereicht).

## Sicherheit

Ein Jellyfin-API-Schlüssel hat Administratorrechte. Manelly hat **noch keine eigene Anmeldung** – wer die Oberfläche
öffnen kann, kann auch die Jellyfin-Verbindung ändern und Sammlungen in Jellyfin bearbeiten. (Sammlungen liest Manelly
mit der Sicht eines Jellyfin-Administrators, weil Jellyfin deren Inhalt nur für einen Benutzer auflöst.) Betreibe Manelly daher nur im Heimnetz oder hinter einem Reverse
Proxy mit Authentifizierung und mache es nicht direkt im Internet erreichbar.

Der Agent verlangt bei jeder Anfrage seinen Schlüssel, spricht aber unverschlüsseltes HTTP – gib seinen Port nur im
Heimnetz frei. Er liest und schreibt nur die Dateien und Ordner, die Manelly ihm nennt (auf Wunsch zusätzlich beschränkt
mit `roots`), legt nur eigene Unterordner an und löscht keine Originale. Den Jellyfin-API-Schlüssel, den Manelly ihm für
den Zeitplan gibt, nutzt er nur für die Liste der laufenden Streams und um neue Dateien zu melden. Die Aufzeichnung
enthält, wer wann was geschaut hat, samt IP-Adresse des Clients – sie bleibt auf dem Jellyfin-Server, und jeder, der
Manelly öffnen kann, sieht sie. Die «Deprecated API»
von JDownloader hat keinen Schlüssel – lass sie auf «nur localhost», dann erreicht sie nur der Agent auf demselben Rechner. Click'n'Load
nimmt – wie bei JDownloader selbst – von jeder Seite Links an, die im Browser offen ist; sie landen nur im Link Grabber
und werden nicht von selbst heruntergeladen. Manellys Port 9666 ist nur vom eigenen Rechner aus erreichbar.
