import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    readonly property var cfg: Plasmoid.configuration
    toolTipMainText: cfg.katzenname
    toolTipSubText: "Anklicken zum Streicheln"

    fullRepresentation: Item {
        id: buehne
        Layout.minimumWidth: 60
        Layout.preferredWidth: root.cfg.revier
        Layout.maximumWidth: root.cfg.revier
        Layout.fillHeight: true
        implicitWidth: root.cfg.revier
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
            jagen:    { bilder: [0, 1, 2, 3], takt: 100 },
            tatzen:   { bilder: [24, 25, 24], takt: 150 },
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
        // Wollknaeuel: rollt im Stammplatz, prallt an den Enden ab und laeuft aus
        readonly property real ballBreite: 9 * faktor
        property real ballX: width * 0.7
        property real ballV: 0
        property int stupser: 0
        function stosse(dir) { ballV = dir * (0.5 + Math.random() * 0.7) * faktor * 2.4 }
        // Wohin eine Katze laufen muss, damit ihre Pfote am Knaeuel ist
        function ballZiel(x, breite, nase) {
            const dir = ballX + ballBreite / 2 >= x + breite / 2 ? 1 : -1
            const ziel = dir > 0 ? ballX - breite * nase : ballX + ballBreite - breite * (1 - nase)
            return { dir: dir, x: Math.max(0, Math.min(width - breite, ziel)) }
        }
        function willSpielen() { return root.cfg.wolle && Math.random() < root.cfg.spielen / 100 }
        Timer {
            interval: 33
            repeat: true
            running: buehne.visible && buehne.ballV !== 0
            onTriggered: {
                const max = Math.max(0, buehne.width - buehne.ballBreite)
                let x = buehne.ballX + buehne.ballV
                if (x < 0 || x > max) { x = Math.max(0, Math.min(max, x)); buehne.ballV *= -0.6 }
                buehne.ballX = x
                buehne.ballV *= 0.95
                if (Math.abs(buehne.ballV) < 0.15) buehne.ballV = 0
            }
        }
        property int richtung: 1
        property real katzeX: 10
        // Sichtbare Leiste im Leistenfenster. Schwebt sie, ist das Fenster hoeher als die Leiste.
        property real leisteOben: 0
        property real basisX: 0
        property real leisteHoehe: height
        readonly property real faktor: Math.max(1, leisteHoehe * root.cfg.groesse / 100 / 18)
        readonly property real tempo: root.cfg.tempo / 100
        readonly property string bildreihe: Qt.resolvedUrl("../images/katze-" + root.cfg.fell + ".png")
        readonly property string guckreihe: Qt.resolvedUrl("../images/gucken-" + root.cfg.fell + ".png")
        function misseLeiste() {
            const oben = Window.window ? Window.window.contentItem : null
            if (!oben) return
            basisX = buehne.mapToItem(oben, 0, 0).x
            const leiste = oben.children.length ? oben.children[0] : null
            // Am genauesten ist der sichtbare Hintergrund der Leiste
            const grund = leiste ? Array.from(leiste.children).find(k => k.visible && k.height > 10 && k.width > 200 && /FrameSvg/.test(String(k))) : null
            if (grund) {
                leisteOben = grund.mapToItem(oben, 0, 0).y
                leisteHoehe = grund.height
                return
            }
            const randOben = leiste && leiste.topPadding > 0 ? leiste.topPadding : 0
            const randUnten = leiste && leiste.bottomPadding > 0 ? leiste.bottomPadding : 0
            leisteOben = buehne.mapToItem(oben, 0, 0).y - randOben
            leisteHoehe = buehne.height + randOben + randUnten
        }
        // Nach links schlafend: Bilder 26 und 27 mit seitenverkehrtem Z, das Spiegeln dreht es wieder richtig
        readonly property int bild: ablauf[zustand].bilder[schritt % ablauf[zustand].bilder.length] + (zustand === "schlafen" && richtung < 0 ? 16 : 0)

        function wechsle(neu, dauer) { zustand = neu; schritt = 0; rest = dauer }
        function zufall(a, b) { return a + Math.floor(Math.random() * (b - a + 1)) }
        function weiter() {
            const w = Math.random()
            if (zustand === "tatzen" && --stupser > 0) { wechsle("jagen", 90); return }
            if (zustand === "tatzen" || zustand === "jagen") { wechsle("sitzen", zufall(20, 60)); return }
            if (zustand === "schnueffeln") { wechsle("kuscheln", 8); herzAnim.restart(); return }
            if (zustand === "kuscheln") { bahnen = zufall(2, 4); wechsle("schrubben", 9999); return }
            if (zustand === "schrubben") {
                if (w < 0.4 && waehleZiel()) wechsle("hin", 9999)
                else wechsle("zurueck", 9999)
                return
            }
            if (zustand !== "gucken" && zustand !== "schlafen" && root.cfg.ausfluege > 0 && (ersteRunde || w < root.cfg.ausfluege / 100) && starteAusflug()) { ersteRunde = false; return }
            if (zustand !== "gucken" && zustand !== "schlafen" && w > 1 - root.cfg.gucken / 100) {
                wechsle("gucken", ablauf.gucken.bilder.length)
                return
            }
            if ((zustand === "sitzen" || zustand === "lecken") && willSpielen()) { stupser = zufall(2, 4); wechsle("jagen", 90); return }
            const schlaf = root.cfg.schlaf / 100, z = Math.random()
            if (zustand === "schlafen") wechsle("strecken", 4)
            else if (zustand === "laufen" || zustand === "gucken") wechsle("sitzen", zufall(20, 60))
            else if (zustand === "strecken") { if (z < 0.5) losLaufen(); else wechsle("sitzen", zufall(20, 60)) }
            else if (z < schlaf) wechsle("schlafen", zufall(150, 450))
            else if (z < schlaf + (1 - schlaf) * 0.8) {
                if (zustand === "sitzen") wechsle("lecken", zufall(14, 28))
                else wechsle("sitzen", zufall(20, 60))
            }
            else losLaufen()
        }
        function losLaufen() {
            if (Math.random() < 0.5) richtung = -richtung
            wechsle("laufen", zufall(12, 34))
        }

        Timer {
            interval: buehne.ablauf[buehne.zustand].takt / buehne.tempo
            running: buehne.visible
            repeat: true
            onTriggered: {
                buehne.misseLeiste()
                // Liegt die Leiste fest an, ist ueber ihr kein Platz fuer "guckRest": Fenster selbst herunterziehen
                if (guckFenster.visible && guckFenster.unten < 0) guckFenster.y += buehne.leisteOben - guckFenster.unten
                buehne.schritt++
                if (buehne.zustand === "laufen") {
                    const max = Math.max(0, buehne.width - katze.width)
                    let x = buehne.katzeX + buehne.richtung * 2 * buehne.faktor
                    if (x <= 0) { x = 0; buehne.richtung = 1 }
                    if (x >= max) { x = max; buehne.richtung = -1 }
                    buehne.katzeX = x
                }
                if (buehne.zustand === "jagen") {
                    const z = buehne.ballZiel(buehne.katzeX, katze.width, 0.78), weg = z.x - buehne.katzeX, t = 3 * buehne.faktor
                    if (Math.abs(weg) <= t) { buehne.katzeX = z.x; buehne.richtung = z.dir; buehne.wechsle("tatzen", 3); return }
                    buehne.richtung = weg > 0 ? 1 : -1
                    buehne.katzeX += buehne.richtung * t
                }
                if (buehne.zustand === "tatzen" && buehne.schritt === 1) buehne.stosse(buehne.richtung)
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

        // Schaut hinter der Leiste hervor. Das Fenster endet am Leistenfenster, bei schwebender
        // Leiste also ueber einer Luecke. Den Rest bis zur Kante zeichnet "guckRest" weiter.
        PlasmaCore.Dialog {
            id: guckFenster
            visualParent: katze
            location: PlasmaCore.Types.BottomEdge
            type: PlasmaCore.Dialog.Tooltip
            flags: Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput
            backgroundHints: PlasmaCore.Dialog.NoBackground
            visible: buehne.visible && buehne.zustand === "gucken"
            readonly property real unten: buehne.Window.window ? y + height - buehne.Window.window.y : 0
            mainItem: Item {
                width: 28 * root.cfg.guckgroesse
                height: 20 * root.cfg.guckgroesse
                clip: true
                Image {
                    source: buehne.guckreihe
                    smooth: true
                    mipmap: true
                    width: 10 * parent.width
                    height: parent.height
                    x: buehne.zustand === "gucken" ? -buehne.bild * parent.width : 0
                    y: buehne.leisteOben - guckFenster.unten
                }
            }
        }
        Item {
            id: guckRest
            parent: buehne.Window.window ? buehne.Window.window.contentItem : buehne
            z: 9999
            visible: guckFenster.visible && height > 0
            clip: true
            x: buehne.Window.window ? guckFenster.x - buehne.Window.window.x : 0
            y: guckFenster.unten
            width: 28 * root.cfg.guckgroesse
            height: Math.max(0, buehne.leisteOben - guckFenster.unten)
            Image {
                source: buehne.guckreihe
                smooth: true
                mipmap: true
                width: 10 * parent.width
                height: 20 * root.cfg.guckgroesse
                x: buehne.zustand === "gucken" ? -buehne.bild * parent.width : 0
                y: parent.height - height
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
            y: buehne.leisteOben + buehne.leisteHoehe - height
            Behavior on x { enabled: buehne.zustand !== "gucken"; NumberAnimation { duration: (buehne.zustand === "schrubben" ? 210 : 90) / buehne.tempo } }
            Item {
                anchors.fill: parent
                clip: true
                transform: Scale { origin.x: ausfluegler.width / 2; xScale: buehne.richtung }
                Image {
                    source: buehne.bildreihe
                    smooth: true
                    mipmap: true
                    width: 28 * katze.width
                    height: katze.height
                    x: buehne.zustand === "gucken" ? 0 : -buehne.bild * katze.width
                }
            }
            Text { text: "\u2665"; color: "#f08c9b"; font.pixelSize: 12; opacity: root.cfg.herzen ? buehne.herz : 0; x: parent.width * 0.4; y: 0 }
        }

        // Wollknaeuel und Begleitung liegen im Stammplatz ueber der Leiste und nehmen keine Klicks an
        Item {
            id: boden
            parent: buehne.Window.window ? buehne.Window.window.contentItem : buehne
            z: 9998
            visible: buehne.visible
            x: buehne.basisX
            width: buehne.width
            Repeater {
                model: ({ kaetzchen: ["kaetzchen"], partner: ["katze"], familie: ["katze", "kaetzchen"] })[root.cfg.begleitung] || []
                Begleiter {
                    required property string modelData
                    required property int index
                    spielplatz: buehne
                    haupt: katze
                    klein: modelData === "kaetzchen"
                    platz: index
                    schlaf: root.cfg.schlaf / 100
                    herzen: root.cfg.herzen
                    reihe: Qt.resolvedUrl("../images/" + modelData + "-" + (klein ? root.cfg.kaetzchenfell : root.cfg.partnerfell) + ".png")
                }
            }
            Image {
                visible: root.cfg.wolle
                source: Qt.resolvedUrl("../images/wolle.png")
                smooth: true
                mipmap: true
                width: buehne.ballBreite
                height: width
                x: buehne.ballX
                y: buehne.leisteOben + buehne.leisteHoehe - height
                rotation: buehne.ballX / (Math.PI * buehne.ballBreite) * 360
            }
        }
        signal gestreichelt()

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
            onClicked: mouse => {
                if (root.cfg.wolle && mouse.x > buehne.ballX - 3 && mouse.x < buehne.ballX + buehne.ballBreite + 3) {
                    buehne.stosse(mouse.x < buehne.ballX + buehne.ballBreite / 2 ? 1 : -1)
                    return
                }
                buehne.gestreichelt()
                herzAnim.restart()
                if (buehne.unterwegs) return // Ausflug nicht unterbrechen
                buehne.wechsle(buehne.zustand === "schlafen" ? "strecken" : "sitzen", buehne.zustand === "schlafen" ? 4 : 10)
            }
        }
    }
}
