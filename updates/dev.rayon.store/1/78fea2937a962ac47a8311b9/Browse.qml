import QtQuick 2.15

Item {
    id: page
    property var host
    readonly property var app: host.current
    readonly property bool shelf: host.tab===0 || !!host.catalog
    readonly property bool empty: !host.apps.length
    Row {
        x:72;y:47;spacing:6
        Image {width:46;height:46;source:"sun.png"}
        Label {text:"Rayon";font.pixelSize:35;font.styleName:"Bold";font.letterSpacing:-1;anchors.verticalCenter:parent.verticalCenter}
    }
    Row {
        x:368;y:44;spacing:26
        visible:!host.catalog
        Repeater {
            model:["Découvrir","Sources","Réglages"]
            Rectangle {
                readonly property bool active:host.tab===index
                readonly property bool chosen:active && host.inTabs
                scale:chosen && !host.reduced?1.045:1
                FocusMotion on scale {enabled:!host.reduced}
                width:tabTitle.implicitWidth+36;height:54;radius:27
                color:chosen?"#e3ffffff":"transparent"
                Label {
                    id:tabTitle
                    anchors.centerIn:parent
                    text:modelData;font.pixelSize:23;font.styleName:"Bold"
                    color:parent.chosen?"#0b0d18":parent.active?"white":"#c5c6d7"
                }
                Rectangle {
                    visible:parent.active && !parent.chosen
                    x:18;y:49;width:parent.width-36;height:4;radius:2;color:host.accent
                }
            }
        }
    }
    Label {visible:!!host.catalog;x:342;y:53;width:820;text:"Sources    /    "+((host.catalog||{}).name||"");font.pixelSize:25;font.styleName:"Bold"}

    Panel {
        width:parent.width;height:parent.height;shown:page.shelf;reduced:host.reduced;offset:-20
        Column {
            x:76;y:166;width:518;spacing:13
            Row {
                spacing:12
                Rectangle {width:12;height:12;radius:6;color:app.accent||host.accent;anchors.verticalCenter:parent.verticalCenter}
                Label {
                    width:490;font.pixelSize:22;color:"#d6d7e7"
                    text:page.empty||app.add?"Sources":(app.local?"Sur le disque   ·   ":app.offline?"Hors ligne   ·   ":"")+(app.publisher||"")
                }
            }
            Label {
                width:parent.width
                font.pixelSize:app.add?53:80;font.styleName:"Bold";font.letterSpacing:-2
                fontSizeMode:Text.HorizontalFit;minimumPixelSize:32
                text:page.empty?(host.catalog && host.catalog.local?"Aucun fichier":"Catalogue vide"):app.name||""
            }
            Label {
                width:510;maximumLineCount:3;wrapMode:Text.Wrap;font.pixelSize:26;lineHeight:1.14;color:"#e2e3ef"
                text:page.empty?(host.catalog && host.catalog.local?"Aucun fichier des catalogues enregistrés dans Applications TV.":"Cette source ne propose aucune application."):app.add?"Ajoutez un catalogue pour découvrir d’autres applications.":app.description||""
            }
        }
        Row {
            id:rail
            x:76;y:475;spacing:24
            readonly property int first:Math.max(0,Math.min(host.index-1,host.apps.length-3))
            Repeater {
                model:3
                Item {
                    id:tile
                    visible:position<host.apps.length
                    readonly property int position:rail.first+index
                    readonly property var info:host.apps[position]||({name:""})
                    readonly property bool chosen:position===host.index && !host.inTabs
                    readonly property color tint:info.accent||"#b9becf"
                    width:360;height:125
                    scale:chosen && !host.reduced?1.025:1
                    FocusMotion on scale {enabled:!host.reduced}
                    Rectangle {
                        anchors.fill:parent;anchors.margins:-7
                        radius:34; border.width:4; border.color:"#faffffff";color:"transparent"
                        visible:tile.chosen
                    }
                    Frost {
                        anchors.fill:parent;radius:27;strength:tile.chosen?0.67:0.56
                        tint:tile.info.add?"#262b3a":Qt.tint("#131626",Qt.rgba(tile.tint.r,tile.tint.g,tile.tint.b,tile.chosen?0.25:0.1))
                    }
                    Rectangle {
                        x:22;y:27;width:71;height:71;radius:23
                        color:icon.status===Image.Ready?"transparent":"#303445"
                        Label {
                            anchors.centerIn:parent;visible:icon.status!==Image.Ready
                            text:tile.info.add?"+":tile.info.name.slice(0,1);font.pixelSize:38
                        }
                        Image {
                            id:icon
                            anchors.centerIn:parent;width:71;height:71
                            sourceSize:Qt.size(144,144);source:tile.info.icon||"";asynchronous:true
                        }
                    }
                    Label {
                        x:114;anchors.verticalCenter:parent.verticalCenter;width:228
                        text:tile.info.name
                        font.styleName:"Bold";font.pixelSize:26;fontSizeMode:Text.HorizontalFit;minimumPixelSize:20
                    }
                }
            }
        }
        Label {
            visible:host.apps.length>3
            x:960;width:244;y:646;horizontalAlignment:Text.AlignRight;color:host.muted
            text:(host.index+1)+" / "+host.apps.length
        }
    }
    Panel {
        width:parent.width;height:parent.height;shown:host.tab===1 && !host.catalog;reduced:host.reduced
        Label {x:76;y:142;text:"Sources";font.pixelSize:49;font.styleName:"Bold";font.letterSpacing:-1}
        Label {visible:host.rows.length>4;x:960;width:244;y:163;horizontalAlignment:Text.AlignRight;color:host.muted;text:(host.sourceIndex+1)+" / "+host.rows.length}
        Column {
            id:list
            readonly property int first:Math.max(0,Math.min(host.sourceIndex-1,host.rows.length-4))
            x:76;y:222;spacing:12
            Repeater {
                model:Math.min(4,host.rows.length)
                Item {
                    id:row
                    readonly property int position:list.first+index
                    readonly property var info:host.rows[position]||({name:""})
                    readonly property bool active:host.sourceIndex===position && !host.inTabs
                    readonly property bool chosen:active && !host.removing
                    readonly property bool removable:!!info.url && !info.builtIn
                    width:1128;height:90
                    Frost {
                        scale:row.chosen && !host.reduced?1.013:1
                        FocusMotion on scale {enabled:!host.reduced}
                        strength:row.chosen?0.89:0.73
                        width:row.removable?950:1128;height:90;radius:23
                        tint:row.chosen?"#fafaff":"#202332"
                        Label {x:30;anchors.verticalCenter:parent.verticalCenter;text:row.info.add?"+":row.info.local?"≡":"↗";font.pixelSize:36;color:row.chosen?"#121423":host.accent}
                        Label {x:96;y:row.info.add?28:10;width:805;font.pixelSize:25;font.styleName:"Bold";text:row.info.name;color:row.chosen?"#121423":"white"}
                        Label {x:96;y:46;width:817;font.pixelSize:20;text:row.info.local?"Freebox Server   /   Applications TV":row.info.url||"";color:row.chosen?"#424860":host.muted}
                    }
                    Frost {
                        scale:row.active && host.removing && !host.reduced?1.035:1
                        FocusMotion on scale {enabled:!host.reduced}
                        strength:row.active && host.removing?0.89:0.67
                        x:964;width:164;height:90;radius:23;visible:row.removable
                        tint:row.active && host.removing?"white":"#25293a"
                        Label {anchors.centerIn:parent;text:"Retirer";font.pixelSize:23;font.styleName:"Bold";color:row.active && host.removing?"#16182b":"white"}
                    }
                }
            }
        }
    }
    Panel {
        width:parent.width;height:parent.height;shown:host.tab===2 && !host.catalog;reduced:host.reduced
        Column {
            x:76;y:138;spacing:16
            Label {text:"Réglages";font.pixelSize:50;font.styleName:"Bold"}
            Repeater {
                model:["Réduire les animations","Rechercher des mises à jour"].concat(host.paired?["Oublier le Server"]:[])
                Frost {
                    scale:chosen && !host.reduced?1.018:1
                    FocusMotion on scale {enabled:!host.reduced}
                    strength:chosen?0.89:0.69
                    readonly property bool chosen:!host.inTabs && host.option===index
                    width:770;height:84;radius:22;tint:chosen?"white":"#202332"
                    Label {x:28;anchors.verticalCenter:parent.verticalCenter;font.styleName:"Bold";color:parent.chosen?"#111323":"white";text:modelData;font.pixelSize:25}
                    Label {x:560;width:180;horizontalAlignment:Text.AlignRight;anchors.verticalCenter:parent.verticalCenter;visible:index===0;text:host.reduced?"Oui":"Non";color:parent.chosen?"#111323":"#d7d9ea"}
                }
            }
            Label {width:730;wrapMode:Text.Wrap;color:host.muted;text:host.option===0?"Conservez les fondus sans les mouvements ni les zooms.":host.option===1?(host.updateResult || "Vérifiez si une nouvelle version de Rayon est disponible."):"Vous pouvez aussi retirer l’accès de Rayon dans Freebox OS."}
            Label {text:"Rayon   "+host.version+"     ·     Mises à jour au démarrage";font.pixelSize:20;color:host.muted}
        }
    }
    Row {
        x:76;y:647;spacing:32
        Hint {button:"OK";action:host.inTabs?"Ouvrir":page.shelf?(page.empty?"Retour":app.add?"Ajouter":"Voir la fiche"):host.removing?"Retirer":host.tab===1 && host.sourceRow.url?"Ouvrir":"Choisir"}
        Hint {visible:!host.inTabs && !host.catalog && (host.tab===0 || (host.tab===1 && !host.sourceIndex) || (host.tab===2 && !host.option));button:"↑";action:"Menu"}
        Hint {visible:!!host.catalog && !!host.catalog.url;button:"Menu";action:"Actualiser"}
        Hint {button:"Retour";action:host.removing?"Annuler":host.catalog?"Sources":host.inTabs || host.tab!==0?"Découvrir":"Quitter"}
    }
}
