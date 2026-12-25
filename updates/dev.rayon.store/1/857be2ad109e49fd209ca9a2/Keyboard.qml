import QtQuick 2.15
import "search.js" as Search

Item {
    id: pad

    property var host
    property var d
    readonly property bool editing:host.screen==="keyboard"
    readonly property int columns:searching ? 6 : 10
    property bool searching
    // Search and source addresses use different grids, so a position in one means nothing in the other.
    onSearchingChanged: {
        pos=0
        read()
    }
    property string value: ""
    property bool upper: false
    property int pos: 0
    // Each key keeps its French name, and shows it in the language of the app.
    readonly property var signs: "abcdefghijklmnopqrstuvwxyz0123456789".split("").concat(["Espace","Effacer","Vider"])
    readonly property var address: ((upper ? "ABCDEFGHIJKLMNOPQRSTUVWXYZ" : "abcdefghijklmnopqrstuvwxyz") + "0123456789.-/:_~").split("").concat([upper ? "abc" : "ABC", "Effacer", ".com", ".fr", ".org", ".github.io", "/rayon.json", "Ajouter"])
    readonly property var letters: searching ? signs : address

    signal submit(string address)
    signal close()
    // The focus moves off the letters: right to the results, up to the field.
    signal leave(int dx, int dy)

    function input(key) {
        if (searching) {
            if (key==="Vider") host.search("")
            else if (key==="Effacer") host.erase()
            else host.type(key==="Espace" ? " " : key)
        } else if (key === "Ajouter")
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
        if (event.key === Qt.Key_Left) {
            if (pos % columns) pos--
        } else if (event.key === Qt.Key_Right) {
            if (pos % columns < columns-1 && pos < letters.length-1) pos++
            else if (searching) leave(1,0)
        } else if (event.key === Qt.Key_Up) {
            if (searching && pos >= 36) pos = 30+(pos-36)*2
            else if (pos >= columns) pos -= columns
            else if (searching) leave(0,-1)
        } else if (event.key === Qt.Key_Down) {
            // The three wide keys each sit below two letters.
            if (searching && pos >= 30 && pos < 36) pos = 36+Math.floor((pos-30)/2)
            else if (pos+columns < letters.length && (!searching || pos < 30)) pos += columns
        } else if (event.key === Qt.Key_Backspace) {
            input("Effacer");
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Select || event.key === Qt.Key_Enter) {
            if (!event.isAutoRepeat || letters[pos] === "Effacer")
                input(letters[pos]);

        } else if (searching && Search.isText(event.text)) {
            input(event.text);
        } else if (!searching && /^[a-zA-Z0-9._~:\/-]$/.test(event.text)) {
            input(event.text);
        }
    }

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 48
        visible: !pad.searching
        d: pad.d
        face: "display"
        font.pixelSize: 44
        text: pad.host.t("Ajouter une source")
    }
    Rectangle {
        x: 64
        y: 142
        width: 1152
        height: 84
        visible: !pad.searching
        radius: 42
        color: pad.d.fill
        antialiasing: true
        Field {
            readonly property string scheme: !pad.value || pad.value.indexOf("://")>=0 ? "" : /^\d+\./.test(pad.value) ? "http://" : "https://"
            x: 36
            width: parent.width-72
            height: parent.height
            d: pad.d
            size: 34
            active: true
            value: scheme+pad.value
            placeholder: pad.host.t("exemple.fr/rayon.json")
        }
    }

    Item {
        visible: pad.searching
        x: 54
        y: 112
        Rectangle {
            width: 436
            height: 64
            radius: 32
            color: pad.d.fill
            antialiasing: true
            Rectangle {
                anchors.fill: parent
                radius: 32
                color: "transparent"
                border.width: 5
                border.color: pad.d.ring
                antialiasing: true
                opacity: host.fieldActive ? 1 : 0
                Soft on opacity { time:120 }
            }
        }
        Glyph { x:22; y:17; width:30; name:"search"; weight:3; color:pad.d.muted }
        Field {
            x: 66
            width: 346
            height: 64
            d: pad.d
            face: "strong"
            size: 28
            active: pad.editing || host.fieldActive
            value: host.query
            caret: host.caret
            placeholder: pad.host.t("Recherche")
        }
    }

    // Building the keys takes longer than anything else here, so each set stays once it is made.
    property bool ready: false
    property bool typed: false
    onVisibleChanged: read()
    function read() {
        if (!visible) return
        if (searching) ready=true
        else typed=true
    }
    Loader {
        x: 54
        y: 190
        // Bit by bit in the background, or at once when it is needed.
        asynchronous: !pad.visible
        active: pad.ready
        visible: pad.searching
        sourceComponent: Keypad { board:pad; searching:true; letters:pad.signs }
    }
    Loader {
        x: 64
        y: 262
        active: pad.typed
        visible: !pad.searching
        sourceComponent: Keypad { board:pad; letters:pad.address }
    }

    Hint {
        d: pad.d
        visible: !pad.searching
        x: 64
        y: 650
        button: pad.host.t("Retour")
        action: pad.host.t("Annuler")
    }
}
