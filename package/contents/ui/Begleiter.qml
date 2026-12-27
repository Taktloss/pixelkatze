import QtQuick

// Zweite Katze, Kaetzchen oder Hund: bleibt in der Naehe der Hauptkatze, schlaeft neben ihr und spielt
Item {
    id: k
    required property var spielplatz
    required property var haupt
    property bool klein: false
    property string hund: ""
    readonly property int rahmen: hund === "dackel" ? 36 : hund ? 30 : 28 // Bildbreite im Streifen
    property int platz: 0
    readonly property bool spieltier: true
    readonly property bool da: true
    readonly property real breite: width
    signal entfernt(var tier)
    Component.onDestruction: entfernt(k)
    // Ziel statt x: x gleitet noch dorthin
    function lage() { return Math.max(0, Math.min(ort, spielplatz.width - width)) }
    function setzeLage(x) { ort = x }
    function dreh(r) { richtung = r }
    function stand() { return zustand }
    function herzchen() { herzAnim.restart() }
    property real schlaf: 0.5
    property bool herzen: true
    property url reihe
    readonly property real nase: klein ? 0.66 : hund ? 0.74 : 0.78

    property string zustand: "sitzen"
    property int schritt: 0
    property int rest: 20
    property int richtung: -1
    property int stupser: 0
    property real ort: spielplatz.width * [0.35, 0.6, 0.8][platz]
    readonly property var folge: spielplatz.ablauf[zustand === "nach" ? "laufen" : zustand]
    // Hunde freuen sich mit wedelndem Schwanz
    readonly property bool wedelt: hund !== "" && (zustand === "freuen" || zustand === "spielkuscheln")
    readonly property int bild: wedelt ? 14 + schritt % 2 : folge.bilder[schritt % folge.bilder.length] + (zustand === "schlafen" && richtung < 0 ? 16 : 0)

    z: klein ? 2 : hund ? 1 : 0
    width: Math.round(haupt.width * rahmen / 28)
    height: haupt.height
    x: Math.round(Math.max(0, Math.min(ort, spielplatz.width - width)))
    y: spielplatz.leisteOben + spielplatz.leisteHoehe - height
    Behavior on x { NumberAnimation { duration: 100 / k.spielplatz.tempo } }

    function wechsle(neu, dauer) { if (neu === zustand && dauer > 9000) return; zustand = neu; schritt = 0; rest = dauer }
    // Platz neben der Hauptkatze, am Rand auf die andere Seite
    function wunsch() {
        const max = Math.max(0, spielplatz.width - width), weit = haupt.width * (klein ? 0.6 : 0.85)
        // Abstaende nach rechts, links und fuer den Dritten weiter aussen
        const rechts = haupt.x + weit * (platz === 2 ? 2 : 1), links = haupt.x + haupt.width - width - weit * (platz === 2 ? 2 : 1)
        const z = platz === 1 ? links : rechts
        return Math.max(0, Math.min(max, z < 0 || z > max ? (platz === 1 ? rechts : links) : z))
    }
    // true, wenn angekommen
    function gehe(ziel, schrittweite) {
        const weg = ziel - ort
        if (Math.abs(weg) <= schrittweite) { ort = ziel; return true }
        richtung = weg > 0 ? 1 : -1
        ort += richtung * schrittweite
        return false
    }
    function weiter() {
        const b = spielplatz, w = Math.random()
        if (zustand === "tatzen" && --stupser > 0) return wechsle("jagen", 90)
        if (zustand === "schlafen") return wechsle("strecken", 4)
        if (zustand === "sitzen" || zustand === "lecken") {
            if (b.ladeEin(k, false)) return
            if (!b.spiel && !b.unterwegs && b.zustand !== "jagen" && b.zustand !== "laufen" && !b.klettert && Math.abs(wunsch() - ort) > width * 0.25) return wechsle("nach", 200)
            if (b.willSpielen()) { stupser = b.zufall(2, klein ? 5 : 3); return wechsle("jagen", 90) }
            if (w < (b.zustand === "schlafen" ? Math.max(schlaf, 0.7) * (schlaf > 0 ? 1 : 0) : schlaf)) return wechsle("schlafen", b.zufall(130, 400))
            if (zustand === "sitzen") return wechsle("lecken", b.zufall(14, 28))
        }
        wechsle("sitzen", b.zufall(20, 60))
    }
    Timer {
        interval: k.folge.takt / k.spielplatz.tempo
        running: k.visible
        repeat: true
        onTriggered: {
            const b = k.spielplatz
            k.schritt++
            if (k.zustand === "nach" && k.gehe(k.wunsch(), 2.5 * b.faktor)) {
                k.richtung = k.haupt.x > k.ort ? 1 : -1
                k.wechsle("sitzen", b.zufall(20, 60))
                return
            }
            if (k.zustand === "jagen") {
                const z = b.ballZiel(k.ort, k.width, k.nase)
                if (k.gehe(z.x, 3.2 * b.faktor)) { k.richtung = z.dir; k.wechsle("tatzen", 3); return }
            }
            if (k.zustand === "tatzen" && k.schritt === 1) b.stosse(k.richtung)
            if (--k.rest <= 0) k.weiter()
        }
    }
    Item {
        anchors.fill: parent
        clip: true
        transform: Scale { origin.x: k.width / 2; xScale: k.richtung }
        Image {
            source: k.reihe
            smooth: true
            mipmap: true
            width: 28 * k.width
            height: k.height
            x: -k.bild * k.width
        }
    }
    Text {
        text: "\u2665"
        color: "#f08c9b"
        font.pixelSize: 10
        x: parent.width * 0.4
        opacity: 0
        SequentialAnimation on opacity {
            id: herzAnim
            running: false
            NumberAnimation { to: k.herzen ? 1 : 0; duration: 150 }
            PauseAnimation { duration: 700 }
            NumberAnimation { to: 0; duration: 400 }
        }
    }
}
