# Pixel-Katze

Eine kleine Pixel-Katze, die in deiner KDE-Taskleiste wohnt.

![Vorschau](docs/vorschau.gif)

- läuft herum, setzt sich, leckt sich die Pfoten, schläft und streckt sich
- besucht deine Programm-Icons, schnüffelt daran und streicht daran entlang
- guckt ab und zu über die Kante der Taskleiste
- freut sich, wenn du sie anklickst

## Installieren

Du brauchst KDE Plasma 6. Lade die Datei `pixelkatze-….plasmoid` von der Seite „Releases“ und installiere sie:

```bash
kpackagetool6 -t Plasma/Applet -i pixelkatze-1.0.0.plasmoid
```

Danach: Rechtsklick auf die Taskleiste, „Miniprogramme hinzufügen“, nach „Pixel-Katze“ suchen und in die Leiste ziehen.

Aktualisieren geht mit `-u` statt `-i`, danach einmal ab- und anmelden. Entfernen:

```bash
kpackagetool6 -t Plasma/Applet -r io.github.taktloss.pixelkatze
```

## Gut zu wissen

- Gedacht für eine waagerechte Taskleiste am unteren Rand. Andere Lagen sind nicht getestet.
- Die Ausflüge brauchen die Fensterleiste von Plasma links von der Katze. Ohne sie bleibt die Katze auf ihrem Platz.

## Selbst bauen

`./bauen.sh` erzeugt das Paket. `python3 tools/zeichnen.py` zeichnet alle Bilder neu (braucht Pillow).

## Lizenz

MIT, siehe [LICENSE](LICENSE).
