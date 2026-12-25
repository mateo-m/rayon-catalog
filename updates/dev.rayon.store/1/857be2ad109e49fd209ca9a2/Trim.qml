import QtQuick 2.15

// Rounds a picture that moves and grows. Each corner of the surrounding colour slides on its own and keeps its size.
Item {
    id: trim
    property rect box
    property int radius: 24
    property color around
    property bool still: false
    Repeater {
        model: 4
        Glider {
            readonly property bool east: index%2
            readonly property bool low: index>1
            readonly property int rim: 12
            toX: east ? trim.box.x+trim.box.width-trim.radius : trim.box.x
            toY: low ? trim.box.y+trim.box.height-trim.radius : trim.box.y
            still: trim.still
            width: trim.radius
            height: trim.radius
            clip: true
            Rectangle {
                x: (parent.east ? -trim.radius : 0)-parent.rim
                y: (parent.low ? -trim.radius : 0)-parent.rim
                width: 2*(trim.radius+parent.rim)
                height: width
                radius: width/2
                color: "transparent"
                border.width: parent.rim
                border.color: trim.around
                antialiasing: true
            }
        }
    }
}
