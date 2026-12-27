import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    toolTipMainText: "Pixel-Katze"
    toolTipSubText: "Anklicken zum Streicheln"

    fullRepresentation: Item {
        id: buehne
        clip: true
        Layout.minimumWidth: 60
        Layout.preferredWidth: 280
        Layout.maximumWidth: 280
        Layout.fillHeight: true
        implicitWidth: 280
        implicitHeight: 34

        // Bilder im Streifen: 0-3 laufen, 4-6 sitzen, 7-9 lecken, 10-11 schlafen, 12-13 strecken
        readonly property var ablauf: ({
            laufen:   { bilder: [0, 1, 2, 3], takt: 130 },
            sitzen:   { bilder: [4, 4, 5, 5, 4, 4, 6, 4, 5, 4], takt: 260 },
            lecken:   { bilder: [7, 8, 9, 8, 7, 8, 9, 8, 9, 8], takt: 190 },
            schlafen: { bilder: [10, 10, 11, 11], takt: 480 },
            strecken: { bilder: [12, 13, 13, 12], takt: 280 },
            hin:         { bilder: [0, 1, 2, 3], takt: 90 },
            zurueck:     { bilder: [0, 1, 2, 3], takt: 90 },
            schnueffeln: { bilder: [14, 15, 14, 15, 14, 14], takt: 200 },
            kuscheln:    { bilder: [16, 17, 17, 16], takt: 320 },
            schrubben:   { bilder: [20, 21, 22, 23], takt: 210 },
            // eigene Bilder aus gucken.png: Pfoten, Kopf, umschauen, greifen, hochziehen
            gucken:   { bilder: [0, 1, 1, 2, 3, 4, 4, 4, 5, 5, 5, 6, 4, 7, 4, 7, 8, 9, 8, 9, 8, 8, 6, 5, 4, 3, 2, 1, 0], takt: 230 }
        })
        property string zustand: "sitzen"
        property int schritt: 0
        property int rest: 12
        property bool ersteRunde: true
        // Ausflug zu den Programm-Icons: Position in Koordinaten der ganzen Taskleiste
        property bool unterwegs: false
        property real tourX: 0
        property real zielX: 0
        property real daheim: 0
        property int bahnen: 0

        // Streicht langsam am Icon entlang, dreht am Ende um und kommt zurueck
        function streiche() {
            const links = zielX + katze.width * 0.1, rechts = zielX + katze.width * 0.95
            tourX += richtung * 1.4 * faktor
            if (richtung > 0 ? tourX < rechts : tourX > links) return
            tourX = richtung > 0 ? rechts : links
            richtung = -richtung
            herzAnim.restart()
            if (--bahnen <= 0) rest = 0
        }

        function symbole() {
            const oben = buehne.Window.window ? buehne.Window.window.contentItem : null
            const treffer = []
            if (!oben) return treffer
            const stapel = [[oben, 0]]
            let zahl = 0
            while (stapel.length && zahl++ < 4000) {
                const [teil, tiefe] = stapel.pop()
                if (/^Task(_QMLTYPE|\()/.test(String(teil)) && teil.visible && teil.width > 15) {
                    treffer.push(teil.mapToItem(oben, 0, 0).x)
                    continue
                }
                if (tiefe < 40) for (const kind of teil.children) stapel.push([kind, tiefe + 1])
            }
            return treffer.sort((a, b) => a - b)
        }
        function heimX() { return katze.mapToItem(buehne.Window.window.contentItem, 0, 0).x }
        function waehleZiel() {
            const eigene = heimX()
            const links = symbole().filter(x => x < eigene - katze.width)
            if (!links.length) return false
            // Nase an die linke Kante des Icons
            zielX = Math.max(0, links[zufall(Math.max(0, links.length - 6), links.length - 1)] - katze.width * 0.82)
            return true
        }
        function starteAusflug() {
            if (!buehne.Window.window || !waehleZiel()) return false
            richtung = 1
            tourX = heimX()
            unterwegs = true
            wechsle("hin", 9999)
            return true
        }
        function gehe(ziel, danach, dauer) {
            const weg = ziel - tourX, tempo = 5 * faktor
            if (Math.abs(weg) <= tempo) { tourX = ziel; richtung = 1; wechsle(danach, dauer); return true }
            richtung = weg > 0 ? 1 : -1
            tourX += richtung * tempo
            return false
        }
        property int richtung: 1
        property real katzeX: 10
        // volle Hoehe der Leiste, nicht nur die des Widgets mit seinem Rand
        readonly property real faktor: Math.max(1, (buehne.Window.window ? buehne.Window.window.height : height) / 18)
        readonly property int bild: ablauf[zustand].bilder[schritt % ablauf[zustand].bilder.length]

        function wechsle(neu, dauer) { zustand = neu; schritt = 0; rest = dauer }
        function zufall(a, b) { return a + Math.floor(Math.random() * (b - a + 1)) }
        function weiter() {
            const w = Math.random()
            if (zustand === "schnueffeln") { wechsle("kuscheln", 8); herzAnim.restart(); return }
            if (zustand === "kuscheln") { bahnen = zufall(2, 4); wechsle("schrubben", 9999); return }
            if (zustand === "schrubben") {
                if (w < 0.4 && waehleZiel()) wechsle("hin", 9999)
                else wechsle("zurueck", 9999)
                return
            }
            if (zustand !== "gucken" && zustand !== "schlafen" && (ersteRunde || w < 0.12) && starteAusflug()) { ersteRunde = false; return }
            if (zustand !== "gucken" && zustand !== "schlafen" && w > 0.8) {
                wechsle("gucken", ablauf.gucken.bilder.length)
                return
            }
            if (zustand === "laufen") wechsle("sitzen", zufall(8, 16))
            else if (zustand === "schlafen") wechsle("strecken", 4)
            else if (zustand === "strecken") losLaufen()
            else if (zustand === "sitzen" && w < 0.5) wechsle("lecken", zufall(14, 28))
            else if (zustand === "sitzen" && w < 0.65) wechsle("schlafen", zufall(30, 60))
            else if (zustand === "lecken" && w < 0.4) wechsle("sitzen", zufall(6, 12))
            else losLaufen()
        }
        function losLaufen() {
            if (Math.random() < 0.5) richtung = -richtung
            wechsle("laufen", zufall(20, 60))
        }

        Timer {
            interval: buehne.ablauf[buehne.zustand].takt
            running: buehne.visible
            repeat: true
            onTriggered: {
                buehne.schritt++
                if (buehne.zustand === "laufen") {
                    const max = Math.max(0, buehne.width - katze.width)
                    let x = buehne.katzeX + buehne.richtung * 2 * buehne.faktor
                    if (x <= 0) { x = 0; buehne.richtung = 1 }
                    if (x >= max) { x = max; buehne.richtung = -1 }
                    buehne.katzeX = x
                }
                if (buehne.zustand === "hin") { if (buehne.gehe(buehne.zielX, "schnueffeln", 14)) return }
                if (buehne.zustand === "schrubben") buehne.streiche()
                if (buehne.zustand === "zurueck" && buehne.gehe(buehne.heimX(), "sitzen", 12)) { buehne.unterwegs = false; return }
                if (!buehne.unterwegs && buehne.Window.window) buehne.daheim = buehne.heimX()
                if (--buehne.rest <= 0) buehne.weiter()
            }
        }

        // Unsichtbarer Platzhalter: merkt sich den Stammplatz im Widget
        Item {
            id: katze
            width: Math.round(28 * buehne.faktor)
            height: 18 * buehne.faktor
            x: Math.round(Math.min(buehne.katzeX, Math.max(0, buehne.width - width)))
            y: buehne.height - height
        }

        // Schaut hinter der Taskleiste hervor: eigenes, nicht anklickbares Fenster direkt ueber der Leiste
        PlasmaCore.Dialog {
            visualParent: katze
            location: PlasmaCore.Types.BottomEdge
            type: PlasmaCore.Dialog.Tooltip
            flags: Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput
            backgroundHints: PlasmaCore.Dialog.NoBackground
            visible: buehne.visible && buehne.zustand === "gucken"
            mainItem: Item {
                width: 28 * 4
                height: 20 * 4
                clip: true
                Image {
                    source: Qt.resolvedUrl("../images/gucken.png")
                    smooth: true
                    mipmap: true
                    width: 10 * parent.width
                    height: parent.height
                    x: buehne.zustand === "gucken" ? -buehne.bild * parent.width : 0
                }
            }
        }

        // Die sichtbare Katze: liegt ueber der ganzen Leiste, nimmt aber keine Klicks an
        Item {
            id: ausfluegler
            parent: buehne.Window.window ? buehne.Window.window.contentItem : buehne
            z: 9999
            visible: buehne.visible && buehne.zustand !== "gucken"
            width: katze.width
            height: katze.height
            x: (buehne.unterwegs ? buehne.tourX : buehne.daheim)
            y: parent.height - height
            Behavior on x { enabled: buehne.zustand !== "gucken"; NumberAnimation { duration: buehne.zustand === "schrubben" ? 210 : 90 } }
            Item {
                anchors.fill: parent
                clip: true
                transform: Scale { origin.x: ausfluegler.width / 2; xScale: buehne.richtung }
                Image {
                    source: Qt.resolvedUrl("../images/katze.png")
                    smooth: true
                    mipmap: true
                    width: 24 * katze.width
                    height: katze.height
                    x: buehne.zustand === "gucken" ? 0 : -buehne.bild * katze.width
                }
            }
            Text { text: "\u2665"; color: "#f08c9b"; font.pixelSize: 12; opacity: buehne.herz; x: parent.width * 0.4; y: 0 }
        }

        property real herz: 0
        SequentialAnimation on herz {
            id: herzAnim
            running: false
            NumberAnimation { to: 1; duration: 150 }
            PauseAnimation { duration: 700 }
            NumberAnimation { to: 0; duration: 400 }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                herzAnim.restart()
                if (buehne.unterwegs) return // Ausflug nicht unterbrechen
                buehne.wechsle(buehne.zustand === "schlafen" ? "strecken" : "sitzen", buehne.zustand === "schlafen" ? 4 : 10)
            }
        }
    }
}
