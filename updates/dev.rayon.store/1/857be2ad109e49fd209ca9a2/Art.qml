import QtQuick 2.15

// Cut-out art for the app, or its cover, its icon or its initial.
Item {
    id: art
    property var app
    property var d
    property bool reduced: false
    property int detail: 960
    // Draws nothing while it loads, for a copy placed over another one.
    property bool calm: false
    property real radius: 24
    property color around: d.canvas
    // False when the corners are rounded by what draws over the art.
    property bool rounded: true
    // Width over height of the picture.
    readonly property real ratio: image.status===Image.Ready && image.implicitHeight ? image.implicitWidth/image.implicitHeight : 16/9
    readonly property bool cutout: !!app.poster
    readonly property url picture: app.poster || app.background || ""
    // In this order Qt finds the copy that the list already shows. In the other one it decodes the picture again.
    onPictureChanged: {
        image.fillMode=app.poster ? Image.PreserveAspectFit : Image.PreserveAspectCrop
        image.source=picture
    }
    readonly property bool bare: !!app.file && (image.status===Image.Null || image.status===Image.Error)

    Image {
        id: image
        anchors.fill: parent
        asynchronous: true
        sourceSize.width: art.detail
        verticalAlignment: art.cutout ? Image.AlignBottom : Image.AlignVCenter
        clip: true
    }
    Part {
        needed: image.status===Image.Loading && !art.cutout && !art.calm
        anchors.fill: parent
        sourceComponent: Skeleton { radius:art.radius; tint:art.d.fill; reduced:art.reduced }
    }
    Part {
        needed: art.rounded && !art.cutout && image.status===Image.Ready
        anchors.fill: parent
        sourceComponent: Corners { radius:art.radius; around:art.around }
    }
    Part {
        needed: art.bare
        width: Math.min(parent.width,parent.height)*0.6
        height: width
        anchors.centerIn: parent
        sourceComponent: AppIcon { app:art.app }
    }
}
