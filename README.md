# Pixel-Katze

Eine kleine Pixel-Katze, die in deiner KDE-Taskleiste wohnt. *(English below)*

![Vorschau](docs/vorschau.gif)

- schläft viel, setzt sich, leckt sich die Pfoten und streckt sich
- besucht ab und zu deine Programm-Icons, schnüffelt daran und streicht daran entlang
- klettert manchmal über die Taskleiste, verschwindet dahinter, guckt wieder hervor und klettert nach vorne zurück
- jedes Tier freut sich einzeln, wenn du es anklickst
- vier Fellfarben: grau getigert, orange, schwarz und creme
- auf Wunsch mit Kätzchen, Partnerkatze oder beidem, dazu ein kleiner Hund: Golden-Retriever-Welpe oder Dackel
- spielt mit einem Wollknäuel, das du auch selbst anstupsen kannst
- zu zweit spielen sie miteinander: Knäuel zurollen, raufen, kuscheln oder eine kurze Runde Fangen. Mit einem Doppelklick lädst du ein Tier und seinen nächsten Nachbarn dazu ein

## Installieren

Du brauchst KDE Plasma 6.

1. Lade die neueste Datei `pixelkatze-….plasmoid` von der Seite [Releases](https://github.com/Taktloss/pixelkatze/releases/latest) herunter.
2. Öffne ein Terminal im Download-Ordner und installiere sie:

   ```bash
   kpackagetool6 -t Plasma/Applet -i pixelkatze-1.4.0.plasmoid
   ```

3. Klicke mit der rechten Maustaste auf die Taskleiste und öffne die Miniprogramm-Auswahl.
4. Suche nach „Pixel-Katze“ und ziehe sie in die Taskleiste, am besten rechts neben die Fensterleiste.

## Einstellen

Rechtsklick auf die Katze, dann ihre Einstellungen öffnen:

| Einstellung | Bedeutung |
|---|---|
| Name | erscheint, wenn du mit der Maus auf die Katze zeigst |
| Fell | grau getigert, orange, schwarz oder creme |
| Größe | in Prozent der Leistenhöhe |
| Tempo | wie schnell sie sich bewegt |
| Breite des Stammplatzes | wie viel Platz sie in der Leiste bekommt |
| Schläft gern | höher heißt mehr Schlaf, 0 heißt nie |
| Ausflüge zu den Icons | höher heißt öfter, 0 heißt nie |
| Über die Leiste klettern | höher heißt öfter, 0 heißt nie |
| Begleitung | keine, Kätzchen, Partnerkatze oder beide |
| Fell der Partnerkatze, Fell des Kätzchens | eigene Fellfarbe für jede Katze |
| Hund | keiner, Golden-Retriever-Welpe oder Dackel |
| Wollknäuel | an oder aus |
| Spielt damit | höher heißt öfter, 0 heißt nie |
| Spielen miteinander | höher heißt öfter, 0 heißt nie. Der Doppelklick geht immer |
| Herzchen | an oder aus |

## Aktualisieren und entfernen

```bash
kpackagetool6 -t Plasma/Applet -u pixelkatze-1.4.0.plasmoid
```

Melde dich danach einmal ab und wieder an, damit Plasma die neue Version lädt.

```bash
kpackagetool6 -t Plasma/Applet -r io.github.taktloss.pixelkatze
```

## Gut zu wissen

- Gedacht für eine waagerechte Taskleiste am unteren Rand, schwebend oder anliegend. Andere Lagen sind nicht getestet.
- Für die Ausflüge muss die Fensterleiste links von der Katze sitzen. Sonst bleibt die Katze auf ihrem Platz.

## Selbst bauen

`./bauen.sh` erzeugt das Paket. `python3 tools/zeichnen.py` zeichnet alle Bilder neu und braucht Pillow.

## English

A little pixel cat that lives in your KDE Plasma 6 panel. It sleeps a lot, grooms itself, visits your task icons and sometimes climbs over the panel, hides behind it, peeks out and climbs back. You can add a kitten, a partner cat, a small dog, and there is a ball of wool to play with. Click an animal to pet it, double-click it to start a game with its nearest friend.

1. Download the latest `.plasmoid` file from [Releases](https://github.com/Taktloss/pixelkatze/releases/latest).
2. Run `kpackagetool6 -t Plasma/Applet -i pixelkatze-1.4.0.plasmoid`.
3. Right-click the panel, open the widget list, search for "Pixel Cat" and drag it into the panel.

Right-click the cat to change its fur, size, speed and habits. The settings page is in German for now.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
