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
    toolTipSubText: "Klick: streicheln, Doppelklick: zusammen spielen"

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
            freuen:   { bilder: [16, 17, 17, 16], takt: 220 },
            // Im gemeinsamen Spiel fuehrt der Spielleiter, die Tiere zeigen nur das passende Bild
            spiellauf:    { bilder: [0, 1, 2, 3], takt: 130 },
            spielsitz:    { bilder: [4, 5], takt: 420 },
            spieltatz:    { bilder: [24, 25], takt: 200 },
            spielkuscheln:{ bilder: [16, 17, 17, 16], takt: 300 }
        })
        // Einmal ueber die Leiste und zurueck, alles aus einem Bildstreifen (klettern-*.png), der immer
        // auf seiner Unterkante steht: [Bild, Hoehe (0 = Boden, 1 = Oberkante der Leiste), Dauer in ms]
        readonly property var kletterplan: [
            [0, 0, 500], [1, 0, 350], [0, 0, 350], [2, 0, 260],
            [3, 0, 200], [4, 0.2, 150], [3, 0.4, 150], [4, 0.6, 150], [3, 0.8, 150], [2, 1, 220],
            [0, 1, 700], [1, 1, 350], [0, 1, 700], [1, 1, 350], [2, 1, 220],
            [5, 1, 220], [6, 1, 220], [5, 1, 200], [7, 1, 130], [8, 1, 130], [9, 1, 130], [10, 1, 260],
            [11, 1, 0],
            [12, 1, 500], [13, 1, 500], [14, 1, 260], [15, 1, 700], [16, 1, 600], [17, 1, 700], [16, 1, 250], [18, 1, 700],
            [16, 1, 500], [19, 1, 180], [16, 1, 400], [20, 1, 230], [16, 1, 230], [20, 1, 230], [16, 1, 600],
            [21, 1, 160], [22, 1, 160], [23, 1, 800], [24, 1, 180], [23, 1, 700], [25, 1, 260],
            [26, 0.8, 160], [27, 0.6, 160], [26, 0.4, 160], [27, 0.2, 160], [26, 0.05, 140], [25, 0, 220], [23, 0, 500], [24, 0, 180], [23, 0, 350]
        ]
        readonly property int versteckt: 22
        property int versteckzeit: 4000
        readonly property bool klettert: zustand === "klettern"
        readonly property var kletterbild: kletterplan[klettert ? Math.min(schritt, kletterplan.length - 1) : versteckt]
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
        // Zufaellige Stelle, moeglichst weit weg von den anderen Tieren
        function freierPlatz() {
            const max = Math.max(0, width - katze.width)
            const andere = Array.from(boden.children).filter(t => t.spieltier).map(t => t.x + t.width / 2)
            let beste = 0, luft = -1
            for (let i = 0; i < 12; i++) {
                const x = zufall(0, max), l = Math.min(katze.width, ...andere.map(a => Math.abs(a - x - katze.width / 2)))
                if (l > luft) { luft = l; beste = x }
            }
            return beste
        }
        function willSpielen() { return !spiel && root.cfg.wolle && Math.random() < root.cfg.spielen / 100 }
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
        readonly property string kletterreihe: Qt.resolvedUrl("../images/klettern-" + root.cfg.fell + ".png")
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
        readonly property int bild: klettert ? 0 : ablauf[zustand].bilder[schritt % ablauf[zustand].bilder.length] + (zustand === "schlafen" && richtung < 0 ? 16 : 0)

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
            if (zustand !== "klettern" && zustand !== "schlafen" && root.cfg.ausfluege > 0 && (ersteRunde || w < root.cfg.ausfluege / 100) && starteAusflug()) { ersteRunde = false; return }
            if (zustand !== "klettern" && zustand !== "schlafen" && w > 1 - root.cfg.gucken / 100) {
                versteckzeit = zufall(3000, 15000)
                wechsle("klettern", kletterplan.length)
                return
            }
            if ((zustand === "sitzen" || zustand === "lecken") && willSpielen()) { stupser = zufall(2, 4); wechsle("jagen", 90); return }
            if ((zustand === "sitzen" || zustand === "lecken") && ladeEin(haupttier, false)) return
            const schlaf = root.cfg.schlaf / 100, z = Math.random()
            if (zustand === "schlafen") wechsle("strecken", 4)
            else if (zustand === "laufen" || zustand === "klettern" || zustand === "freuen") wechsle("sitzen", zufall(20, 60))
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
            interval: (buehne.klettert ? buehne.kletterbild[2] || buehne.versteckzeit : buehne.ablauf[buehne.zustand].takt) / buehne.tempo
            running: buehne.visible
            repeat: true
            onTriggered: {
                buehne.misseLeiste()
                // Liegt die Leiste fest an, ist ueber ihr kein Platz fuer "guckRest": Fenster selbst herunterziehen
                if (guckFenster.visible && guckFenster.unten < 0) guckFenster.y += buehne.leisteOben - guckFenster.unten
                buehne.schritt++
                // Hinter der Leiste laeuft sie ein Stueck und kommt woanders wieder hervor
                if (buehne.klettert && buehne.schritt === buehne.versteckt)
                    buehne.katzeX = buehne.freierPlatz()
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

        // ---- Alle Tiere gemeinsam ----
        // Die Hauptkatze mit denselben Funktionen wie ein Begleiter
        QtObject {
            id: haupttier
            readonly property real breite: katze.width
            readonly property real nase: 0.78
            readonly property bool da: !buehne.unterwegs && !buehne.klettert
            function lage() { return katze.x }
            function setzeLage(x) { buehne.katzeX = x; buehne.daheim = buehne.basisX + katze.x }
            function dreh(r) { buehne.richtung = r }
            function stand() { return buehne.zustand }
            function wechsle(z, dauer) { if (buehne.zustand !== z) buehne.wechsle(z, dauer) }
            function herzchen() { herzAnim.restart() }
        }
        function alleTiere() { return [haupttier].concat(Array.from(boden.children).filter(t => t.spieltier)).filter(t => t.da) }
        function imSpiel(t) { return !!spiel && (spiel.a === t || spiel.b === t) }
        // Das Tier unter der Maus; liegen mehrere uebereinander, das mit der naechsten Mitte
        function tierBei(x) {
            const nah = t => Math.abs(t.lage() + t.breite / 2 - x)
            return alleTiere().filter(t => nah(t) <= t.breite * 0.45).sort((a, b) => nah(a) - nah(b))[0] || null
        }
        function anklicken(x) {
            const t = tierBei(x)
            // Das Knaeuel ist klein und liegt vorn, deshalb hat es Vorrang
            if (root.cfg.wolle && !spiel && x > ballX - 3 && x < ballX + ballBreite + 3) { stosse(x < ballX + ballBreite / 2 ? 1 : -1); return }
            if (!t) return
            t.herzchen()
            if (imSpiel(t)) return
            if (t.stand() === "schlafen") t.wechsle("strecken", 4)
            else t.wechsle("freuen", 8)
        }

        // Gemeinsames Spiel von zwei Tieren: { a, b, art, phase, warte, runden, dran, zielA, zielB }
        property var spiel: null
        // Sucht einen Spielpartner. Beim Doppelklick wird er notfalls geweckt, sonst entscheidet der Zufall.
        function ladeEin(tier, sofort) {
            if (spiel || !tier.da || (!sofort && Math.random() >= root.cfg.miteinander / 100)) return false
            const wach = t => ["sitzen", "lecken", "freuen"].includes(t.stand()) || (sofort && ["schlafen", "strecken", "laufen", "nach"].includes(t.stand()))
            const fern = t => Math.abs(t.lage() - tier.lage())
            const partner = alleTiere().filter(t => t !== tier && wach(t)).sort((a, b) => fern(a) - fern(b))[0]
            if (!partner || !(sofort ? wach(tier) : true)) return false
            const ballFrei = root.cfg.wolle && !alleTiere().some(t => ["jagen", "tatzen"].includes(t.stand()))
            const arten = ["raufen", "kuscheln", "fangen"].concat(ballFrei ? ["ball", "ball"] : [])
            return beginne(tier, partner, arten[zufall(0, arten.length - 1)])
        }
        function beginne(eins, zwei, art) {
            // a sitzt links und schaut nach rechts, b sitzt rechts und schaut nach links
            const links = eins.lage() + eins.breite / 2 <= zwei.lage() + zwei.breite / 2
            const a = links ? eins : zwei, b = links ? zwei : eins
            const luecke = { ball: ballBreite * 3.5, raufen: 1 * faktor, kuscheln: -2 * faktor, fangen: 3 * faktor }[art]
            const spanne = a.breite * a.nase + luecke + b.breite * b.nase
            if (spanne > width) return art === "ball" && beginne(eins, zwei, "kuscheln")
            const mitte = art === "ball" ? ballX + ballBreite / 2 - luecke / 2 - a.breite * a.nase + spanne / 2
                                         : (a.lage() + b.lage() + b.breite) / 2
            const start = Math.max(0, Math.min(width - spanne, mitte - spanne / 2))
            const platz = (t, x) => Math.max(0, Math.min(width - t.breite, x))
            if (art === "ball") ballV = 0
            spiel = { a: a, b: b, art: art, phase: "treffen", warte: 0, runden: { ball: zufall(5, 9), raufen: zufall(5, 9), kuscheln: 1, fangen: 2 }[art], dran: zufall(0, 1),
                      zielA: platz(a, start), zielB: platz(b, start + a.breite * a.nase + luecke - (1 - b.nase) * b.breite), zeit: 0 }
            return true
        }
        // Ein Schritt zum Ziel, true wenn angekommen
        function schrittZu(t, ziel, weite) {
            const weg = ziel - t.lage()
            if (Math.abs(weg) <= weite) { t.setzeLage(ziel); return true }
            t.dreh(weg > 0 ? 1 : -1)
            t.wechsle("spiellauf", 9999)
            t.setzeLage(t.lage() + (weg > 0 ? weite : -weite))
            return false
        }
        function spielEnde(tier) {
            if (!spiel || (tier && !imSpiel(tier))) return
            const s = spiel
            spiel = null
            for (const t of [s.a, s.b]) if (t !== tier) t.wechsle("sitzen", zufall(20, 50))
        }
        function spielschritt() {
            const s = spiel, a = s.a, b = s.b, weite = 2 * faktor
            if (++s.zeit > 400) { spielEnde(null); return } // hoechstens rund 40 Sekunden
            if (s.warte > 0) { s.warte--; return }
            if (s.phase === "treffen") {
                const da = schrittZu(a, s.zielA, weite), db = schrittZu(b, s.zielB, weite)
                if (da) { a.dreh(1); a.wechsle("spielsitz", 9999) }
                if (db) { b.dreh(-1); b.wechsle("spielsitz", 9999) }
                if (da && db) { s.phase = s.art; s.warte = 4 }
                return
            }
            const dran = s.dran ? b : a, anderer = s.dran ? a : b
            if (s.phase === "ball" || s.phase === "raufen") {
                if (s.runden-- <= 0) { s.phase = "freude"; return }
                anderer.wechsle("spielsitz", 9999)
                dran.wechsle("spieltatz", 9999)
                if (s.phase === "ball") {
                    // Knaeuel liegt danach vor den Pfoten des anderen
                    const vorA = a.lage() + a.breite * a.nase, vorB = b.lage() + b.breite * (1 - b.nase) - ballBreite
                    rollen.to = Math.max(0, Math.min(width - ballBreite, s.dran ? vorA : vorB))
                    rollen.restart()
                }
                s.dran = 1 - s.dran
                s.warte = s.phase === "ball" ? 11 : zufall(4, 7)
            } else if (s.phase === "kuscheln" || s.phase === "freude") {
                a.wechsle("spielkuscheln", 9999)
                b.wechsle("spielkuscheln", 9999)
                a.herzchen()
                b.herzchen()
                s.phase = "schluss"
                s.warte = s.art === "kuscheln" ? 40 : 16
            } else if (s.phase === "fangen") {
                // Einer laeuft bis ans Ende, der andere hinterher; danach umgekehrt
                const rechts = s.dran === 1, vorn = rechts ? b : a, hinten = rechts ? a : b
                const ende = rechts ? width - vorn.breite : 0, folgt = rechts ? ende - hinten.breite * 0.8 : vorn.breite * 0.8
                const angekommen = schrittZu(vorn, ende, weite)
                if (angekommen) { vorn.dreh(rechts ? -1 : 1); vorn.wechsle("spielsitz", 9999) }
                if (schrittZu(hinten, Math.max(0, Math.min(width - hinten.breite, folgt)), weite * 0.9) && angekommen) {
                    hinten.dreh(rechts ? 1 : -1)
                    hinten.wechsle("spieltatz", 9999)
                    s.warte = 8
                    s.dran = 1 - s.dran
                    if (--s.runden <= 0) s.phase = "freude"
                }
            } else spielEnde(null)
        }
        Timer {
            interval: 100 / buehne.tempo
            repeat: true
            running: buehne.visible && buehne.spiel !== null
            onTriggered: buehne.spielschritt()
        }
        NumberAnimation { id: rollen; target: buehne; property: "ballX"; duration: 800 / buehne.tempo; easing.type: Easing.OutQuad }

        // Unsichtbarer Platzhalter: merkt sich den Stammplatz im Widget
        Item {
            id: katze
            width: Math.round(28 * buehne.faktor)
            height: 18 * buehne.faktor
            x: Math.round(Math.min(buehne.katzeX, Math.max(0, buehne.width - width)))
            y: buehne.height - height
        }

        // Klettert ueber die Leiste. Was ueber das Leistenfenster hinausragt, zeichnet "guckFenster", den Rest
        // "guckRest" im Leistenfenster. Beide zeigen dasselbe Bild an derselben Stelle, daher sieht man keine Naht.
        PlasmaCore.Dialog {
            id: guckFenster
            visualParent: buehne
            location: PlasmaCore.Types.BottomEdge
            type: PlasmaCore.Dialog.Tooltip
            flags: Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput
            backgroundHints: PlasmaCore.Dialog.NoBackground
            visible: buehne.visible && buehne.klettert
            readonly property real unten: buehne.Window.window ? y + height - buehne.Window.window.y : 0
            mainItem: Kletterkatze {
                spielplatz: buehne
                haupt: katze
                width: buehne.width
                height: Math.ceil(27 * buehne.faktor)
                versatzX: buehne.Window.window ? guckFenster.x - buehne.Window.window.x : 0
                versatzY: guckFenster.unten - height
            }
        }
        Kletterkatze {
            id: guckRest
            spielplatz: buehne
            haupt: katze
            parent: buehne.Window.window ? buehne.Window.window.contentItem : buehne
            z: 9999
            visible: guckFenster.visible
            versatzY: Math.max(0, guckFenster.unten)
            y: versatzY
            width: parent.width
            height: Math.max(0, parent.height - y)
        }

        // Die sichtbare Katze: liegt ueber der ganzen Leiste, nimmt aber keine Klicks an
        Item {
            id: ausfluegler
            parent: buehne.Window.window ? buehne.Window.window.contentItem : buehne
            z: 9999
            visible: buehne.visible && !buehne.klettert
            width: katze.width
            height: katze.height
            x: (buehne.unterwegs ? buehne.tourX : buehne.daheim)
            y: buehne.leisteOben + buehne.leisteHoehe - height
            Behavior on x { enabled: !buehne.klettert; NumberAnimation { duration: (buehne.zustand === "schrubben" ? 210 : 90) / buehne.tempo } }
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
                    x: -buehne.bild * katze.width
                }
            }
            Text { text: "\u2665"; color: "#f08c9b"; font.pixelSize: 12; opacity: root.cfg.herzen ? buehne.herz : 0; x: parent.width * 0.4; y: 0 }
        }

        // Wollknaeuel und Begleitung liegen im Stammplatz ueber der Leiste und nehmen keine Klicks an
        Item {
            id: boden
            parent: buehne.Window.window ? buehne.Window.window.contentItem : buehne
            z: 10000 // vor der grossen Katze, damit kleine Tiere nicht verschwinden
            visible: buehne.visible
            x: buehne.basisX
            width: buehne.width
            Repeater {
                model: ({ kaetzchen: ["kaetzchen"], partner: ["katze"], familie: ["katze", "kaetzchen"] }[root.cfg.begleitung] || []).concat(root.cfg.hund === "keiner" ? [] : ["hund"])
                Begleiter {
                    onEntfernt: tier => buehne.spielEnde(tier)
                    required property string modelData
                    required property int index
                    spielplatz: buehne
                    haupt: katze
                    klein: modelData === "kaetzchen"
                    platz: index
                    hund: modelData === "hund" ? root.cfg.hund : ""
                    schlaf: root.cfg.schlaf / 100
                    herzen: root.cfg.herzen
                    reihe: Qt.resolvedUrl("../images/" + modelData + "-" + (hund ? hund : klein ? root.cfg.kaetzchenfell : root.cfg.partnerfell) + ".png")
                }
            }
            Image {
                visible: root.cfg.wolle
                z: 3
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
            onClicked: mouse => buehne.anklicken(mouse.x)
            onDoubleClicked: mouse => {
                const t = buehne.tierBei(mouse.x)
                if (t) buehne.ladeEin(t, true)
            }
        }
    }
}
