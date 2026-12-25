import QtQuick 2.15

// One app in a row or a grid, with its name below.
Item {
    id: tile
    property var d
    property var item: ({})
    property bool chosen: false
    // The parts that travel to the app page.
    readonly property Item plate: face
    readonly property Item picture: art
    readonly property Item caption: word
    readonly property Item badge: null
    readonly property Item story: null
    // The app page shows its parts for now.
    property bool lifted: false
    visible: !lifted
    width: 214
    height: 168

    Item {
        id: face
        width: parent.width
        height: 122
        readonly property real toScale: tile.chosen ? 1.04 : 1
        scale: toScale
        GlideScale on scale { enabled:!tile.d.reduced }
        Rectangle { anchors.fill:parent; radius:24; color:tile.item.add ? tile.d.fill : tile.d.ground(tile.item); antialiasing:true }
        Art {
            id: art
            visible: !tile.item.add
            anchors.fill: parent
            anchors.topMargin: tile.item.poster ? 12 : 0
            app: tile.item
            d: tile.d
            detail: 420
            reduced: tile.d.reduced
        }
        Part { needed:!!tile.item.add; anchors.centerIn:parent; sourceComponent:Round { width:58; glyph:"plus"; color:tile.d.focus } }
    }
    Label {
        id: word
        y: 136
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        d: tile.d
        face: "strong"
        font.pixelSize: tile.d.small
        text: tile.item.name || ""
    }
}
