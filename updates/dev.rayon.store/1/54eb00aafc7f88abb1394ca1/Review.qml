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
    readonly property bool gallery:(step==="preview" || step==="gallery" || step==="confirm") && host.previews.length>0
    readonly property bool actionFocused:step==="confirm"
    readonly property string stage:gallery?"confirm":step
    readonly property color tint:app.accent||host.accent
    readonly property color highlight:Qt.tint("#ffffff",Qt.rgba(tint.r,tint.g,tint.b,0.51))
    readonly property var app: host.current
    readonly property bool installing: ["confirm", "working", "ready", "instructions"].indexOf(stage) >= 0
    readonly property string origin: app.url ? app.url.split("/")[2] : "Freebox Server   /   Applications TV"
    readonly property string action: ({
        "confirm": app.url && !app.offline ? "Préparer l’installation" : "Vérifier le fichier",
        "ready": "Ouvrir FreeStore",
        "remove": "Retirer la source",
        "forget": "Oublier le Server",
        "notice": "Retour",
        "instructions": "Retour"
    })[stage] || ""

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
        visible:!review.gallery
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
        y: review.gallery?46:141
        spacing: 24
        visible: review.installing

        Image {
            visible: !!app.icon
            source: app.icon || ""
            asynchronous: true
            sourceSize: Qt.size(144, 144)
            width: review.gallery?90:106
            height: width
        }

        Column {
            spacing: 6

            Label {
                width: review.gallery?530:980
                font.pixelSize: review.gallery?46:52
                font.styleName:"Bold"
                font.letterSpacing: -1
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 27
                text: app.name || ""
            }

            Label {
                width: review.gallery?530:980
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
        y: review.gallery?152:review.installing ? 285 : 164
        width: review.gallery && review.origin.length<51?640:1130
        spacing: review.gallery?7:14

        Label {
            width: parent.width
            wrapMode: review.gallery ? Text.WrapAnywhere : Text.Wrap
            maximumLineCount: 3
            font.styleName:"Bold"
            color: review.installing ? review.highlight : "white"
            font.pixelSize: review.gallery?(review.origin.length<51?22:18):stage === "confirm" ? (review.origin.length > 65 ? 20 : 28) : review.installing ? 32 : 45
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
            })[stage] || ""
        }

        Label {
            width: parent.width
            maximumLineCount: step === "remove" ? 7 : 5
            wrapMode: Text.Wrap
            font.pixelSize: review.gallery?20:(stage === "confirm" && review.origin.length > 65)?21:24
            lineHeight: 1.15
            color: "#e0e3f0"
            text: {
                switch (stage) {
                case "confirm":
                    if(review.gallery) {
                        var local=app.url.indexOf("http://")===0?"Source locale non chiffrée. ":""
                        return local+(host.paired?"Confirmez ensuite dans FreeStore.":"Validez Rayon sur le Server à la première connexion.\nConnexion HTTP. Utilisez un réseau de confiance.")
                    }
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
    Previews {
        anchors.fill:parent
        visible:review.gallery
        host:review.host
        z:3
    }
    Frost {
        scale:(review.gallery?review.actionFocused:host.screen===step) && !host.reduced ? 1.025 : 1
        FocusMotion on scale {enabled:!host.reduced}
        strength:review.gallery && !review.actionFocused ? 0.68 : 0.9
        visible: !!review.action
        x: 76
        y: review.gallery?269:526
        width: call.implicitWidth + 70
        height: review.gallery?63:70
        radius: 35
        tint: review.gallery && !review.actionFocused ? "#33374c" : review.installing ? review.highlight : "white"

        Label {
            id: call

            anchors.centerIn: parent
            font.pixelSize: 25
            font.styleName:"Bold"
            color: review.gallery && !review.actionFocused ? "white" : "#10111d"
            text: review.action
        }

    }

    Row {
        x: 76
        visible:!review.gallery || review.actionFocused
        y: 646
        spacing: 32

        Hint {
            visible: !!review.action
            button: "OK"
            action: step === "notice" || step === "instructions" ? "Retour" : "Valider"
        }

        Hint {visible:review.gallery;button:"↓";action:"Aperçus"}
        Hint {
            visible: step !== "notice" && step !== "instructions"
            button: "Retour"
            action: review.gallery?"Fermer":step === "working" ? "Arrêter" : "Annuler"
        }

    }

}
