import QtQuick 2.15

Item {
    id: review

    property var host
    property string step: ""
    Connections {
        target:review.host
        function onScreenChanged() {
            if (!host.browsing && host.screen!=="keyboard") review.step=host.screen
        }
    }
    readonly property bool enlarged:step==="preview"
    readonly property bool gallery:(enlarged || step==="confirm") && host.previews.length>0
    readonly property color tint:app.accent||host.accent
    readonly property color highlight:Qt.tint("#ffffff",Qt.rgba(tint.r,tint.g,tint.b,0.51))
    readonly property var app: host.current
    readonly property bool installing: ["confirm", "working", "ready", "instructions"].indexOf(step) >= 0
    readonly property string origin: app.url ? app.url.split("/")[2] : "Freebox Server   /   Applications TV"
    readonly property string action: ({
        "confirm": app.url && !app.offline ? "Préparer l’installation" : "Vérifier le fichier",
        "ready": "Ouvrir FreeStore",
        "remove": "Retirer la source",
        "forget": "Oublier le Server",
        "notice": "Retour",
        "instructions": "Retour"
    })[step] || ""

    function permissions(requested) {
        var keys = Object.keys(requested);
        var names = {
            "net_wan": "Internet",
            "net_gw": "Freebox Server",
            "net_lan": "Réseau local",
            "gw_downloader": "Téléchargements",
            "gw_explorer": "Fichiers"
        };
        if (!keys.length)
            return "L’application ne déclare aucune demande d’accès.";

        var summary = keys.map(function(key) {
            return (Object.prototype.hasOwnProperty.call(names, key) ? names[key] : key) + (requested[key] === "optional" ? " (facultatif)" : "");
        }).join(", ");
        return summary.length > 104 || /[\u0000-\u001f\u202a-\u202e]/.test(summary) ? "Accès déclarés par l’application (" + keys.length + "). Liste trop longue ou illisible." : "Accès demandés    " + summary;
    }

    Row {
        x: 76
        y: 50
        spacing: 14

        Image {
            width: 42
            height: 42
            source: "sun.png"
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 26
            font.styleName:"Bold"
            text: "Rayon"
        }

    }

    Row {
        x: 76
        y: 141
        spacing: 24
        visible: review.installing

        Image {
            visible: !!app.icon
            source: app.icon || ""
            asynchronous: true
            sourceSize: Qt.size(144, 144)
            width: 106
            height: 106
        }

        Column {
            spacing: 6

            Label {
                width: review.gallery?435:980
                font.pixelSize: 52
                font.styleName:"Bold"
                font.letterSpacing: -1
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 27
                text: app.name || ""
            }

            Label {
                width: review.gallery?435:980
                color: host.muted
                wrapMode: Text.Wrap
                maximumLineCount: 2
                text: app.file ? "Version " + app.version + "    ·    " + Math.ceil(app.bytes / 1024) + " Ko    ·    " + app.id : ""
                font.pixelSize: app.id && app.id.length > 65 ? 18 : 22
            }

        }

    }

    Column {
        x: 76
        y: review.installing ? 285 : 164
        width: review.gallery?540:1130
        spacing: 14

        Label {
            width: parent.width
            wrapMode: Text.Wrap
            maximumLineCount: 3
            font.styleName:"Bold"
            color: review.installing ? review.highlight : "white"
            font.pixelSize: step === "confirm" ? (review.origin.length > 65 ? 20 : 28) : review.installing ? 32 : 45
            text: ({
                "confirm": review.origin,
                "ready": "Fichier vérifié",
                "working": host.status,
                "instructions": "Confirmez dans Mes applications",
                "notice": "Rayon",
                "loading": "Ouverture du catalogue…",
                "disk": host.status,
                "remove": "Retirer cette source ?",
                "forget": "Oublier le Server ?"
            })[step] || ""
        }

        Label {
            width: parent.width
            maximumLineCount: step === "remove" ? 7 : 5
            wrapMode: Text.Wrap
            font.pixelSize: review.gallery || (step === "confirm" && review.origin.length > 65) ? 21 : 24
            lineHeight: 1.15
            color: "#e0e3f0"
            text: {
                switch (step) {
                case "confirm":
                    var warning = app.local ? "" : app.offline ? "Hors ligne. Seuls les fichiers sur le disque sont disponibles.\n" : app.url && app.url.indexOf("http://") === 0 ? "Cette source locale utilise une connexion non chiffrée.\n" : "";
                    return warning + (host.paired ? "FreeStore vous demandera de confirmer l’installation." : "Validez Rayon sur l’écran du Server à la première connexion.\nLa connexion au Server utilise HTTP. Choisissez un réseau de confiance.");
                case "working":
                    return "";
                case "ready":
                    return review.permissions(host.access) + "\n\nVous allez quitter Rayon. Confirmez l’installation dans Mes applications.";
                case "instructions":
                    return "Si FreeStore ne s’ouvre pas, ouvrez ce fichier dans Disques.\n\n" + host.directory.slice(1).replace("/", " → ") + " → " + host.installer;
                case "notice":
                    return host.notice;
                case "loading":
                    return host.loadingUrl;
                case "remove":
                    return host.sourceRow.url + "\n\nVos applications et vos fichiers resteront sur la Freebox.";
                case "forget":
                    return "À la prochaine installation, vous devrez autoriser Rayon sur l’écran du Server.";
                default:
                    return "";
                }
            }
        }

    }

    Rectangle {
        x:76;y:396;width:540;height:8;radius:4
        color:"#33374d";visible:step==="working" || step==="loading" || step==="disk";clip:true
        Rectangle {
            width:parent.width;height:parent.height;radius:4;color:review.highlight
            transformOrigin:Item.Left
            scale:host.progress>=0 ? host.progress : 1
            opacity:host.progress>=0 ? 1 : 0.55
            SequentialAnimation on opacity {
                running:parent.visible && host.progress<0 && !host.reduced
                loops:Animation.Infinite
                OpacityAnimator {from:0.4;to:1;duration:700}
                OpacityAnimator {from:1;to:0.4;duration:700}
            }
        }
    }
    Item {
        visible:review.gallery
        z:3
        x:review.enlarged?0:660;y:review.enlarged?0:149
        width:review.enlarged?1280:544;height:review.enlarged?720:370
        Rectangle {visible:review.enlarged;anchors.fill:parent;color:"#080912"}
        Rectangle {
            visible:!review.enlarged
            width:552;height:314;x:-4;y:-4;radius:6
            color:"#1bffffff"
        }
        Image {
            id:shot
            anchors.horizontalCenter:parent.horizontalCenter
            y:review.enlarged?26:0
            width:review.enlarged?1088:544;height:review.enlarged?612:306
            fillMode:Image.PreserveAspectFit
            asynchronous:true
            sourceSize:Qt.size(1088,612)
            source:review.gallery && review.visible ? host.previews[host.previewIndex] || "" : ""
            opacity:status===Image.Ready?1:0
            Behavior on opacity {OpacityAnimator {duration:120}}
        }
        Label {
            visible:shot.status!==Image.Ready
            anchors.horizontalCenter:parent.horizontalCenter;y:review.enlarged?324:136
            text:shot.status===Image.Error?"Aperçu indisponible":"Chargement…"
        }
        Hint {visible:review.enlarged;x:96;y:654;button:"Retour";action:"Voir la fiche"}
        Hint {visible:review.enlarged && host.previews.length>1;anchors.right:parent.right;anchors.rightMargin:96;y:654;button:"← →";action:"Aperçus"}
        Row {
            anchors.horizontalCenter:parent.horizontalCenter
            y:review.enlarged?665:330;spacing:12
            visible:host.previews.length>1
            Repeater {
                model:host.previews.length
                Rectangle {
                    width:host.previewIndex===index?28:10;height:10;radius:5
                    color:host.previewIndex===index?"white":"#6d7181"
                }
            }
        }
    }
    Frost {
        scale:host.screen===step && !host.reduced ? 1.025 : 1
        FocusMotion on scale {enabled:!host.reduced}
        strength:0.87
        visible: !!review.action
        x: 76
        y: 526
        width: call.implicitWidth + 70
        height: 70
        radius: 35
        tint: review.installing ? review.highlight : "white"

        Label {
            id: call

            anchors.centerIn: parent
            font.pixelSize: 25
            font.styleName:"Bold"
            color: "#10111d"
            text: review.action
        }

    }

    Row {
        x: 76
        y: 646
        spacing: 32

        Hint {
            visible: !!review.action
            button: "OK"
            action: step === "notice" || step === "instructions" ? "Retour" : "Valider"
        }

        Hint {visible:review.gallery;button:"↑";action:"Agrandir"}
        Hint {visible:review.gallery && host.previews.length>1;button:"← →";action:"Aperçus"}
        Hint {
            visible: step !== "notice" && step !== "instructions"
            button: "Retour"
            action: step === "working" ? "Arrêter" : "Annuler"
        }

    }

}
