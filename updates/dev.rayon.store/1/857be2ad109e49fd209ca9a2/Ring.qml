import QtQuick 2.15

// Marks the picture in focus, with a gap between the two.
Marker {
    id: ring
    property rect picture
    property real corner: 24
    target: Qt.rect(picture.x-9,picture.y-9,picture.width+18,picture.height+18)
    radius: corner+9
    line: 5
    edge: d.ring
}
