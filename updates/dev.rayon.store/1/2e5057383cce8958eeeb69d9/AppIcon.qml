import QtQuick 2.15

Rectangle {
    id: badge
    property var app
    readonly property string inlineIcon: app && app.artwork && app.artwork.iconData || ""
    readonly property bool loaded: image.status === Image.Ready
    property string failedData: ""
    radius: width * 0.27
    color: loaded ? "transparent" : "#303445"

    Label {
        anchors.centerIn: parent
        visible: !badge.loaded
        text: badge.app.add ? "+" : (badge.app.name || "").slice(0, 1)
        font.pixelSize: badge.width * 0.52
    }
    Image {
        id: image
        anchors.fill: parent
        sourceSize: Qt.size(144,144)
        fillMode: Image.PreserveAspectFit
        source: badge.inlineIcon !== badge.failedData && badge.inlineIcon || badge.app.icon || ""
        asynchronous: true
        onStatusChanged: if (status === Image.Error && badge.inlineIcon) badge.failedData = badge.inlineIcon
    }
}
