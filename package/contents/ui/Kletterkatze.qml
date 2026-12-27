import QtQuick

// Ausschnitt der kletternden Katze. Die Lage wird im Leistenfenster gerechnet und um den Versatz
// des Ausschnitts verschoben, damit sich zwei Ausschnitte nahtlos ergaenzen.
Item {
    id: ausschnitt
    required property var spielplatz
    required property var haupt
    property real versatzX: 0
    property real versatzY: 0
    clip: true
    Item {
        clip: true
        width: ausschnitt.haupt.width
        height: 26 * ausschnitt.spielplatz.faktor
        x: Math.round(ausschnitt.spielplatz.basisX + ausschnitt.haupt.x) - ausschnitt.versatzX
        y: Math.round(ausschnitt.spielplatz.leisteOben + ausschnitt.spielplatz.leisteHoehe * (1 - ausschnitt.spielplatz.kletterbild[1])) - height - ausschnitt.versatzY
        Image {
            source: ausschnitt.spielplatz.kletterreihe
            smooth: true
            mipmap: true
            width: 28 * parent.width
            height: parent.height
            x: -ausschnitt.spielplatz.kletterbild[0] * parent.width
        }
    }
}
