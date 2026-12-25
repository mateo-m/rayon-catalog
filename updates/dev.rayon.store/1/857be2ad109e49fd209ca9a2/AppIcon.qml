import QtQuick 2.15
import "tone.js" as Tone

Rectangle {
    id: badge
    property var app
    readonly property string inlineIcon: app && app.artwork && app.artwork.iconData || ""
    readonly property bool loaded: image.status === Image.Ready
    property string failedData: ""
    radius: width * 0.24
    antialiasing: true
    color: loaded ? "transparent" : Tone.solid(app && app.accent)

    Image {
        id: image
        anchors.fill: parent
        sourceSize: Qt.size(144,144)
        fillMode: Image.PreserveAspectFit
        source: badge.app ? badge.inlineIcon !== badge.failedData && badge.inlineIcon || badge.app.icon || "" : ""
        asynchronous: true
        onStatusChanged: if (status === Image.Error && badge.inlineIcon) badge.failedData = badge.inlineIcon
    }
    // Below the picture in this file, so that it knows whether there is one before it lays out its letter.
    Label {
        anchors.centerIn: parent
        visible: !badge.loaded
        text: badge.loaded ? "" : (badge.app && badge.app.name || "").slice(0, 1)
        color: Tone.ink(badge.color)
        font.pixelSize: badge.width * 0.56
    }
}
