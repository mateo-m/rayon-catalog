import QtQuick 2.15

// The large card of one app: its icon, name and description beside its art.
Item {
    id: banner
    property var d
    property var app: ({})
    // The parts that travel to the app page.
    readonly property Item plate: ground
    readonly property Item picture: art
    readonly property Item caption: title
    readonly property Item badge: art.bare ? null : icon
    readonly property Item story: about
    // The app page shows its parts for now.
    property bool lifted: false
    visible: !lifted
    width: 1172
    height: 360

    Rectangle { id:ground; anchors.fill:parent; radius:36; color:banner.d.ground(banner.app); antialiasing:true }
    Column {
        x: 52
        width: 478
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        AppIcon { id:icon; visible:!art.bare; width:88; height:88; app:banner.app }
        Item { visible:!art.bare; width:1; height:2 }
        Title { id:title; width:parent.width; d:banner.d; size:56; text:banner.app.name || "" }
        Label {
            id: about
            visible: text!==""
            width: parent.width
            d: banner.d
            wrapMode: Text.Wrap
            maximumLineCount: 4
            leading: 1.3
            color: banner.d.soft(ground.color)
            text: banner.app.description || ""
        }
    }
    Art {
        id: art
        readonly property bool cut: !!banner.app.poster
        x: cut ? 560 : parent.width-28-width
        y: cut ? 30 : 28
        width: cut ? 600 : height*16/9
        height: parent.height-(cut ? 30 : 56)
        app: banner.app
        d: banner.d
        around: ground.color
        reduced: banner.d.reduced
    }
}
