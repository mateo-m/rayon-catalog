import QtQuick 2.15

// What one step of a tray says. It keeps its words while it leaves.
Column {
    id: body
    property var host
    property string step
    property bool shown: false
    // False while the tray closes, so nothing changes on its way out.
    property bool live: true
    property var d
    readonly property bool working: step==="working" || step==="disk"
    readonly property var words: ({
        "ready": [host.t("Fichier conforme au catalogue"),""],
        "working": [host.status,""],
        "disk": [host.status,""],
        "instructions": host.simulation ? [host.t("Simulation terminée"),""] : [host.t("Confirmez dans Mes applications"),
            host.t("Si FreeStore ne s’ouvre pas, ouvrez ce fichier dans Disques.")+"\n"+host.directory.slice(1).replace("/"," → ")+" → "+host.installer],
        "notice": [host.notice,""],
        "remove": [host.t("Retirer cette source ?"),host.sourceRow.url+"\n"+host.t("Vos applications et vos fichiers resteront sur la Freebox.")],
        "forget": [host.t("Oublier le Server ?"),host.t("À la prochaine installation, vous devrez autoriser Rayon sur l’écran du Server.")]
    })[step] || ["",""]
    property var kept: ["",""]
    property string access: ""
    property string origin: ""
    property real progress: -1
    readonly property real measured: host.progress
    // The status and the progress clear just before the next step begins, so they wait for it.
    onMeasuredChanged: Qt.callLater(read)
    onWordsChanged: Qt.callLater(read)
    onStepChanged: read()
    onLiveChanged: read()
    onShownChanged: read()
    Component.onCompleted: read()
    // Takes the words of a step ahead, while the tray is closed.
    function fill(next) {
        step=next
        kept=words
        origin=site()
        wheel.ready=true
        lay()
    }
    function site() { return host.current.url ? host.current.url.split("/")[2] : "" }
    // Text that has just changed moves its neighbours at the next frame. The card needs its height now.
    function lay() {
        copy.forceLayout()
        facts.forceLayout()
        forceLayout()
    }
    function read() {
        if (!live || !shown) return
        progress=measured
        kept=words
        access=permissions(host.access)
        origin=site()
    }

    function permissions(requested) {
        var keys = Object.keys(requested);
        var names = {
            "net_wan": "Internet",
            "net_gw": "Freebox Server",
            "net_lan": host.t("Réseau local"),
            "gw_downloader": host.t("Téléchargements"),
            "gw_explorer": host.t("Fichiers")
        };
        if (!keys.length)
            return host.t("Aucun");

        var summary = keys.map(function(key) {
            var name = Object.prototype.hasOwnProperty.call(names, key) ? names[key] : key;
            return requested[key] === "optional" ? host.t("%1 (facultatif)", name) : name;
        }).join(", ");
        return summary.length > 104 || /[\u0000-\u001f\u202a-\u202e]/.test(summary) ? host.t("%1 accès. Liste trop longue ou illisible.", keys.length) : summary;
    }

    spacing: 24
    opacity: shown ? 1 : 0
    visible: shown || fade.running
    Soft on opacity { id:fade; enabled:!body.d.reduced && body.live }

    // The icon above belongs to the tray, because it stays from one step to the next.
    Item { visible:body.step!=="disk"; width:1; height:96 }
    Activity {
        visible: body.step==="disk"
        anchors.horizontalCenter: parent.horizontalCenter
        width: 56
        height: 56
        tint: body.d.ink
        reduced: body.d.reduced
    }
    Column {
        id: copy
        width: parent.width
        spacing: 12
        Label {
            d: body.d
            face: "display"
            width: parent.width
            visible: text!==""
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 6
            leading: 1.22
            font.pixelSize: text.length>70 ? 27 : 36
            text: body.kept[0]
        }
        Label {
            d: body.d
            width: parent.width
            visible: text!==""
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 7
            leading: 1.35
            font.pixelSize: body.d.small+2
            color: body.d.muted
            text: body.kept[1]
        }
    }
    Activity {
        id: wheel
        visible: body.step==="working"
        anchors.horizontalCenter: parent.horizontalCenter
        progress: body.progress
        reduced: body.d.reduced
        tint: progress<0 ? body.d.ink : body.d.ring
        width: progress<0 ? height : parent.width
        height: 48
    }
    Column {
        id: facts
        visible: body.step==="ready"
        width: parent.width
        spacing: 14
        Fact { width:parent.width; d:body.d; name:body.host.t("Accès"); value:body.access }
        // The full host stays readable here, because its end names the owner.
        Fact { width:parent.width; d:body.d; ruled:true; name:body.host.t("Source"); value:body.origin }
    }
    Hint {
        visible: body.working
        anchors.horizontalCenter: parent.horizontalCenter
        d: body.d
        // Each step has a body of its own, which fades in with its words in place.
        still: true
        button: body.host.t("Retour")
        action: body.host.t(body.step==="working" ? "Quitter la préparation" : "Annuler")
    }
    // The buttons belong to the tray too.
    Item { visible:!body.working; width:1; height:68 }
}
