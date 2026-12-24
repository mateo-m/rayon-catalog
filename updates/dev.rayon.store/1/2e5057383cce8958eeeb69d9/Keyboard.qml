import QtQuick 2.15

Item {
    id: pad

    property bool reduced
    property string value: ""
    property bool upper: false
    property int pos: 0
    readonly property var letters: ((upper ? "ABCDEFGHIJKLMNOPQRSTUVWXYZ" : "abcdefghijklmnopqrstuvwxyz") + "0123456789.-/:_~").split("").concat([upper ? "abc" : "ABC", "Effacer", ".com", ".fr", ".org", ".github.io", "/rayon.json", "Ajouter"])

    signal submit(string address)
    signal close()

    function input(key) {
        if (key === "Ajouter")
            submit(value);
        else if (key === "Effacer")
            value = value.slice(0, -1);
        else if (key === "ABC" || key === "abc")
            upper = !upper;
        else if (value.length + key.length <= 256)
            value += key;
    }

    Keys.onPressed: {
        event.accepted = true;
        if (event.key === Qt.Key_Back || event.key === Qt.Key_Escape) {
            if (!event.isAutoRepeat)
                close();

            return;
        }
        if (event.key === Qt.Key_Left && pos % 10) {
            pos--;
        } else if (event.key === Qt.Key_Right && pos % 10 < 9) {
            pos++;
        } else if (event.key === Qt.Key_Up && pos >= 10) {
            pos -= 10;
        } else if (event.key === Qt.Key_Down && pos < 40) {
            pos += 10;
        } else if (event.key === Qt.Key_Backspace) {
            input("Effacer");
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Select || event.key === Qt.Key_Enter) {
            if (!event.isAutoRepeat || pos === 43)
                input(letters[pos]);

        } else if (/^[a-zA-Z0-9._~:\/-]$/.test(event.text)) {
            input(event.text);
        }
    }

    Label {
        x: 68
        y: 48
        text: "Ajouter une source"
        font.pixelSize: 46
        font.styleName:"Bold"
        font.letterSpacing: -1
    }

    Label {
        x: 68
        y: 119
        text: "Adresse du catalogue sans https:// ou adresse IP locale."
        color: "#c6cadd"
    }

    Rectangle {
        x: 68
        y: 171
        width: 1144
        height: 75
        radius: 21
        color: "#c0202436"

        Label {
            x: 23
            width: 1090
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideLeft
            font.pixelSize: 29
            text: pad.value ? (pad.value.indexOf("://") >= 0 ? "" : /^\d+\./.test(pad.value) ? "http://" : "https://") + pad.value + "│" : "exemple.fr/rayon.json"
            color: pad.value ? "white" : "#a6adc4"
        }

    }

    Grid {
        x: 68
        y: 275
        columns: 10
        spacing: 10

        Repeater {
            model: pad.letters

            Rectangle {
                scale:pad.pos===index && !pad.reduced?1.045:1
                FocusMotion on scale {enabled:!pad.reduced}
                width: 105
                height: 59
                radius: 17
                color: pad.pos === index ? "#e6ffffff" : index === 49 ? "#dc98401e" : "#b92b3043"

                Label {
                    width: parent.width - 8
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    font.pixelSize: index < 42 ? 27 : 21
                    font.styleName:"Bold"
                    color: pad.pos === index ? "#121521" : "white"
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 16
                }

            }

        }

    }

    Row {
        x: 68
        y: 646
        spacing: 32

        Hint {
            button: "OK"
            action: "Choisir"
        }

        Hint {
            button: "Retour"
            action: "Annuler"
        }

    }

}
