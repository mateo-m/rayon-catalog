import QtQuick 2.15

// Rounds a picture by painting the surrounding colour over its corners. Qt clips to rectangles only.
Item {
    id: corners
    property real radius: 24
    property color around
    clip: true
    Rectangle {
        readonly property real rim: Math.ceil(corners.radius*0.45)+1
        anchors.fill: parent
        anchors.margins: -rim
        radius: corners.radius+rim
        color: "transparent"
        border.width: rim
        border.color: corners.around
        antialiasing: true
    }
}
