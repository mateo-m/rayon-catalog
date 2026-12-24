import QtQuick 2.15

Item {
    id:gallery
    property var host
    readonly property bool focusedRow:host.screen==="gallery"
    readonly property bool enlarged:host.screen==="preview"
    readonly property var pictures:visible ? host.previews : []
    readonly property int selected:host.previewIndex
    readonly property int first:Math.max(0,Math.min(selected-1,pictures.length-3))

    Label {
        x:76;y:357
        font.pixelSize:28;font.styleName:"Bold"
        text:"Aperçus"
    }
    Label {
        visible:gallery.pictures.length>3
        x:1010;y:363;width:194;horizontalAlignment:Text.AlignRight
        text:(gallery.selected+1)+" / "+gallery.pictures.length
        color:host.muted
    }
    Row {
        x:76;y:407;spacing:24
        Repeater {
            model:Math.min(3,gallery.pictures.length)
            Item {
                id:tile
                readonly property int position:gallery.first+index
                readonly property bool chosen:gallery.focusedRow && position===gallery.selected
                width:360;height:203
                scale:chosen && !host.reduced?1.025:1
                FocusMotion on scale {enabled:!host.reduced}
                Rectangle {
                    anchors.fill:parent;anchors.margins:-6;radius:10
                    border.width:4;border.color:"white";color:"transparent"
                    visible:tile.chosen
                }
                Rectangle {anchors.fill:parent;color:"#151827";border.color:"#383b4c";radius:4}
                Image {
                    id:thumb
                    anchors.fill:parent
                    source:gallery.pictures[tile.position] || ""
                    sourceSize:Qt.size(540,304)
                    fillMode:Image.PreserveAspectFit
                    asynchronous:true
                    opacity:status===Image.Ready?1:0
                    Behavior on opacity {OpacityAnimator {duration:130}}
                }
                Label {
                    visible:thumb.status!==Image.Ready
                    anchors.centerIn:parent;color:host.muted
                    text:thumb.status===Image.Error?"Aperçu indisponible":"Chargement…"
                }
            }
        }
    }
    Row {
        visible:gallery.focusedRow
        x:76;y:646;spacing:30
        Hint {button:"OK";action:"Agrandir"}
        Hint {visible:gallery.pictures.length>1;button:"← →";action:"Parcourir"}
        Hint {button:"↑";action:"Installation"}
        Hint {button:"Retour";action:"Voir la fiche"}
    }
    Rectangle {
        anchors.fill:parent
        color:"#080912"
        visible:gallery.enlarged
        Image {
            id:large
            x:96;y:26;width:1088;height:612
            source:gallery.enlarged ? gallery.pictures[gallery.selected] || "" : ""
            fillMode:Image.PreserveAspectFit
            sourceSize:Qt.size(1088,612)
            asynchronous:true
            opacity:status===Image.Ready?1:0
            Behavior on opacity {OpacityAnimator {duration:120}}
        }
        Label {
            visible:large.status!==Image.Ready;anchors.centerIn:parent
            text:large.status===Image.Error?"Aperçu indisponible":"Chargement…"
        }
        Hint {x:96;y:654;button:"Retour";action:"Aperçus"}
        Label {visible:gallery.pictures.length>1;anchors.horizontalCenter:parent.horizontalCenter;y:654;text:(gallery.selected+1)+" / "+gallery.pictures.length}
        Hint {visible:gallery.pictures.length>1;anchors.right:parent.right;anchors.rightMargin:96;y:654;button:"← →";action:"Parcourir"}
    }
}
