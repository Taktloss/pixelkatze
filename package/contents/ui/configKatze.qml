import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_katzenname: katzenname.text
    property string cfg_fell
    property alias cfg_groesse: groesse.value
    property alias cfg_tempo: tempo.value
    property alias cfg_revier: revier.value
    property alias cfg_schlaf: schlaf.value
    property alias cfg_ausfluege: ausfluege.value
    property alias cfg_gucken: gucken.value
    property alias cfg_guckgroesse: guckgroesse.value
    property alias cfg_herzen: herzen.checked

    Kirigami.FormLayout {
        QQC2.TextField { id: katzenname; Kirigami.FormData.label: "Name:" }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Fell:"
            textRole: "text"
            valueRole: "wert"
            model: [
                { text: "Grau getigert", wert: "grau" },
                { text: "Orange", wert: "orange" },
                { text: "Schwarz", wert: "schwarz" },
                { text: "Creme", wert: "creme" }
            ]
            currentIndex: Math.max(0, model.findIndex(m => m.wert === cfg_fell))
            onActivated: cfg_fell = currentValue
        }
        QQC2.SpinBox { id: groesse; Kirigami.FormData.label: "Größe in % der Leistenhöhe:"; from: 60; to: 140; stepSize: 5 }
        QQC2.SpinBox { id: tempo; Kirigami.FormData.label: "Tempo in %:"; from: 50; to: 150; stepSize: 10 }
        QQC2.SpinBox { id: revier; Kirigami.FormData.label: "Breite des Stammplatzes:"; from: 60; to: 800; stepSize: 20 }
        Item { Kirigami.FormData.isSection: true }
        QQC2.SpinBox { id: schlaf; Kirigami.FormData.label: "Schläft gern (0 = nie):"; from: 0; to: 90; stepSize: 5 }
        QQC2.SpinBox { id: ausfluege; Kirigami.FormData.label: "Ausflüge zu den Icons (0 = nie):"; from: 0; to: 50; stepSize: 1 }
        QQC2.SpinBox { id: gucken; Kirigami.FormData.label: "Über die Leiste gucken (0 = nie):"; from: 0; to: 50; stepSize: 1 }
        QQC2.SpinBox { id: guckgroesse; Kirigami.FormData.label: "Größe beim Gucken:"; from: 2; to: 7 }
        QQC2.CheckBox { id: herzen; Kirigami.FormData.label: "Herzchen:"; text: "anzeigen" }
    }
}
