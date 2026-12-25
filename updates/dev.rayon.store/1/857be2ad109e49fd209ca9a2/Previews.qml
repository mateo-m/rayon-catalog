import QtQuick 2.15

// The row of screenshots at full size. It grows out of the small row on the app page and returns to it.
Item {
    id: gallery
    property var host
    // The place of the small screenshot.
    property rect from
    readonly property alias d: look
    Look { id:look; theme:gallery.host.design; seen:gallery.visible; turn:8 }
    property int frames: 0
    onPicturesChanged: frames=Math.max(frames,pictures.length)
    readonly property bool shown: host.screen==="preview"
    // True once the small row is in place. The frames are built then, and they stay for the next time.
    property bool ready: false
    property var pictures: []
    onReadyChanged: Qt.callLater(prepare)
    function prepare() { if (ready) read() }
    function read() { if (pictures!==host.previews) pictures=host.previews }
    readonly property int selected: host.previewIndex
    readonly property color plate: "#2a2b2f"
    readonly property color wall: "#0c0c0d"
    // Same gap as the small row, at this size.
    readonly property int pitch: 1147
    // It stays present until the pictures are back in their row.
    property bool grown: false
    property bool present: false
    visible: shown || present
    // The large pictures decode once the row is still.
    property bool still: false
    onShownChanged: follow()
    onVisibleChanged: follow()
    function follow() {
        if (!visible || grown===shown) return
        // At the size of the small row, so that their corners change with the wall.
        if (!present) read()
        present=true
        grown=shown
        Qt.callLater(rest)
    }
    function rest() {
        if (room.moving) return
        present=still=grown
    }

    Rectangle {
        anchors.fill: parent
        color: gallery.wall
        opacity: gallery.grown ? 1 : 0
        Fade on opacity { enabled:!gallery.d.reduced; rise:[0,1]; fall:[0,1] }
    }
    Glider {
        id: room
        // The small row can move while this one is away.
        toX: gallery.grown ? 96 : gallery.from.x
        toY: gallery.grown ? 26 : gallery.from.y
        toScale: gallery.grown ? 1 : gallery.from.width/1088
        still: gallery.d.reduced || !gallery.present
        onMovingChanged: Qt.callLater(gallery.rest)
        Glider {
            toX: -gallery.selected*gallery.pitch
            still: !gallery.shown || gallery.d.reduced
            Repeater {
                model: gallery.frames
                Item {
                    id: frame
                    readonly property bool near: Math.abs(index-gallery.selected)<3
                    readonly property bool ready: small.status===Image.Ready || large.status===Image.Ready
                    visible: index<gallery.pictures.length
                    x: index*gallery.pitch
                    width: 1088
                    height: 612
                    // Already loaded by the small row, so the picture is there from the first frame.
                    Image { id:small; anchors.fill:parent; source:frame.near ? gallery.pictures[index] || "" : ""; sourceSize:Qt.size(720,405); fillMode:Image.PreserveAspectFit; asynchronous:true }
                    Image {
                        id: large
                        anchors.fill: parent
                        source: gallery.still && Math.abs(index-gallery.selected)<2 ? gallery.pictures[index] || "" : ""
                        sourceSize: Qt.size(1088,612)
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }
                    // At the size of the small row, its rounder corners cover these and fade with the wall.
                    Repeater {
                        model: 2
                        Item {
                            readonly property int radius: index ? 59 : 30
                            visible: frame.ready
                            anchors.fill: parent
                            opacity: index===0 || !gallery.grown ? 1 : 0
                            Fade on opacity { enabled:!gallery.d.reduced && frame.near; rise:[0,1]; fall:[0,1] }
                            Corners { anchors.fill:parent; radius:parent.radius; around:index ? gallery.d.canvas : gallery.wall }
                            Rectangle { anchors.fill:parent; radius:parent.radius; color:"transparent"; border.width:2; border.color:gallery.plate; antialiasing:true }
                        }
                    }
                    Skeleton { anchors.fill:parent; radius:30; tint:gallery.plate; visible:!frame.ready && large.status!==Image.Error; reduced:gallery.d.reduced }
                    Activity {
                        anchors.centerIn: parent
                        visible: small.status===Image.Loading && small.progress>0 && small.progress<1
                        reduced: gallery.d.reduced
                        width: parent.width*0.6
                        progress: small.progress
                    }
                    Label { d:gallery.d; color:"#ffffff"; visible:!frame.ready && large.status===Image.Error; anchors.centerIn:parent; text:gallery.host.t("Aperçu indisponible") }
                }
            }
        }
    }
    Item {
        anchors.fill: parent
        opacity: gallery.grown ? 1 : 0
        Fade on opacity { enabled:!gallery.d.reduced; rise:[0,1]; fall:[0,1] }
        Hint { d:gallery.d; ink:"#ffffff"; key:gallery.plate; x:96; y:656; button:gallery.host.t("Retour"); action:gallery.host.t("Fermer") }
        Hint {
            visible: gallery.pictures.length>1
            anchors.right: parent.right
            anchors.rightMargin: 96
            y: 656
            d: gallery.d
            ink: "#ffffff"
            key: gallery.plate
            arrows: ["left","right"]
            action: (gallery.selected+1)+" / "+gallery.pictures.length
        }
    }
}
