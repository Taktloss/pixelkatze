import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_katzenname: katzenname.text
    property string cfg_fell
    property string cfg_begleitung
    property string cfg_partnerfell
    property string cfg_kaetzchenfell
    property string cfg_hund
    property alias cfg_wolle: wolle.checked
    property alias cfg_spielen: spielen.value
    property alias cfg_miteinander: miteinander.value
    readonly property var felle: [
        { text: "Grau getigert", wert: "grau" },
        { text: "Orange", wert: "orange" },
        { text: "Schwarz", wert: "schwarz" },
        { text: "Creme", wert: "creme" }
    ]
    property alias cfg_groesse: groesse.value
    property alias cfg_tempo: tempo.value
    property alias cfg_revier: revier.value
    property alias cfg_schlaf: schlaf.value
    property alias cfg_ausfluege: ausfluege.value
    property alias cfg_gucken: gucken.value
    property alias cfg_herzen: herzen.checked

    Kirigami.FormLayout {
        QQC2.TextField { id: katzenname; Kirigami.FormData.label: "Name:" }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Fell:"
            textRole: "text"
            valueRole: "wert"
            model: felle
            currentIndex: Math.max(0, model.findIndex(m => m.wert === cfg_fell))
            onActivated: cfg_fell = currentValue
        }
        QQC2.SpinBox { id: groesse; Kirigami.FormData.label: "Größe in % der Leistenhöhe:"; from: 60; to: 140; stepSize: 5 }
        QQC2.SpinBox { id: tempo; Kirigami.FormData.label: "Tempo in %:"; from: 50; to: 150; stepSize: 10 }
        QQC2.SpinBox { id: revier; Kirigami.FormData.label: "Breite des Stammplatzes:"; from: 60; to: 800; stepSize: 20 }
        Item { Kirigami.FormData.isSection: true }
        QQC2.SpinBox { id: schlaf; Kirigami.FormData.label: "Schläft gern (0 = nie):"; from: 0; to: 90; stepSize: 5 }
        QQC2.SpinBox { id: ausfluege; Kirigami.FormData.label: "Ausflüge zu den Icons (0 = nie):"; from: 0; to: 50; stepSize: 1 }
        QQC2.SpinBox { id: gucken; Kirigami.FormData.label: "Über die Leiste klettern (0 = nie):"; from: 0; to: 50; stepSize: 1 }
        Item { Kirigami.FormData.isSection: true }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Begleitung:"
            textRole: "text"
            valueRole: "wert"
            model: [
                { text: "Keine", wert: "keine" },
                { text: "Kätzchen", wert: "kaetzchen" },
                { text: "Partnerkatze", wert: "partner" },
                { text: "Partnerkatze und Kätzchen", wert: "familie" }
            ]
            currentIndex: Math.max(0, model.findIndex(m => m.wert === cfg_begleitung))
            onActivated: cfg_begleitung = currentValue
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Fell der Partnerkatze:"
            textRole: "text"
            valueRole: "wert"
            model: felle
            currentIndex: Math.max(0, model.findIndex(m => m.wert === cfg_partnerfell))
            onActivated: cfg_partnerfell = currentValue
            enabled: cfg_begleitung === "partner" || cfg_begleitung === "familie"
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Fell des Kätzchens:"
            textRole: "text"
            valueRole: "wert"
            model: felle
            currentIndex: Math.max(0, model.findIndex(m => m.wert === cfg_kaetzchenfell))
            onActivated: cfg_kaetzchenfell = currentValue
            enabled: cfg_begleitung === "kaetzchen" || cfg_begleitung === "familie"
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Hund:"
            implicitContentWidthPolicy: QQC2.ComboBox.WidestText
            textRole: "text"
            valueRole: "wert"
            model: [
                { text: "Keiner", wert: "keiner" },
                { text: "Golden-Retriever-Welpe", wert: "welpe" },
                { text: "Dackel", wert: "dackel" }
            ]
            currentIndex: Math.max(0, model.findIndex(m => m.wert === cfg_hund))
            onActivated: cfg_hund = currentValue
        }
        QQC2.CheckBox { id: wolle; Kirigami.FormData.label: "Wollknäuel:"; text: "anzeigen" }
        QQC2.SpinBox { id: spielen; enabled: wolle.checked; Kirigami.FormData.label: "Spielt damit (0 = nie):"; from: 0; to: 50; stepSize: 1 }
        QQC2.SpinBox { id: miteinander; enabled: cfg_hund !== "keiner" || cfg_begleitung !== "keine"; Kirigami.FormData.label: "Spielen miteinander (0 = nie):"; from: 0; to: 50; stepSize: 1 }
        QQC2.CheckBox { id: herzen; Kirigami.FormData.label: "Herzchen:"; text: "anzeigen" }
    }
}
