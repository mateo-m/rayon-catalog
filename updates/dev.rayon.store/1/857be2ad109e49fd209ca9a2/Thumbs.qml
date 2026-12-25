import QtQuick 2.15

// Screenshots below the fold. Their top edge shows on the app page so the row is easy to find.
Item {
    id: thumbs
    property var host
    property var d
    // The frames stay when the page closes, because building them delays the next page.
    property int frames: 0
    property var pictures: []
    onPicturesChanged: frames=Math.max(frames,pictures.length)
    // Pictures start to load once the page is in place. Decoding them would slow its arrival.
    property bool still: false
    property var ready: []
    onStillChanged: load()
    function load() { if (still && ready!==pictures) ready=pictures }
    readonly property var live: host.previews
    onLiveChanged: read()
    onVisibleChanged: read()
    function read() { if (visible) fill() }
    function fill() {
        if (pictures===live) return
        ready=[]
        pictures=live
        load()
    }
    readonly property int selected: host.previewIndex
    readonly property int pitch: 506
    readonly property real start: -Math.max(0,Math.min(selected*pitch,pictures.length*pitch-26-1172))
    readonly property real spot: start+selected*pitch
    Glider {
        toX: thumbs.start
        still: thumbs.d.reduced
        Repeater {
            model: thumbs.frames
            Item {
                visible: index<thumbs.pictures.length
                x: index*thumbs.pitch
                width: 480
                height: 270
                Rectangle { anchors.fill:parent; radius:26; color:thumbs.d.fill; antialiasing:true }
                Image {
                    id: thumb
                    anchors.fill: parent
                    source: Math.abs(index-thumbs.selected)<4 ? thumbs.ready[index] || "" : ""
                    sourceSize: Qt.size(720,405)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    opacity: status===Image.Ready ? 1 : 0
                    Soft on opacity {}
                }
                Corners { visible:thumb.status===Image.Ready; anchors.fill:parent; radius:26; around:thumbs.d.canvas }
                Skeleton { anchors.fill:parent; radius:26; tint:thumbs.d.fill; visible:thumb.status===Image.Loading || thumbs.ready!==thumbs.pictures; reduced:thumbs.d.reduced }
                Label { d:thumbs.d; color:thumbs.d.muted; visible:thumb.status===Image.Error; anchors.centerIn:parent; text:thumbs.host.t("Aperçu indisponible") }
                Rectangle { anchors.fill:parent; radius:26; color:"transparent"; border.width:2; border.color:thumbs.d.rule; antialiasing:true }
            }
        }
        Ring {
            d: thumbs.d
            shown: thumbs.host.screen==="gallery"
            picture: Qt.rect(thumbs.selected*thumbs.pitch,0,480,270)
            corner: 26
        }
    }
}
