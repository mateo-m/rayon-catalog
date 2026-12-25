import QtQuick 2.15

Item {
    id: field
    property var d
    property string value
    property string placeholder
    property int caret: value.length
    property bool active: false
    property string face: "text"
    property real size: 28
    property color ink: d.ink
    clip: true
    TextMetrics {
        id: before
        font: line.font
        text: field.value.slice(0,field.caret)
    }
    Label {
        id: line
        d: field.d
        face: field.face
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: field.size
        x: !field.active ? 0 : field.value ? Math.min(0,field.width-before.advanceWidth-10) : 9
        width: field.active ? implicitWidth : field.width
        color: field.value ? field.ink : field.d.muted
        text: field.value || field.placeholder
    }
    Rectangle {
        id: caret
        visible: field.active
        Travel {
            item: caret
            toX: field.value ? Math.round(line.x+before.advanceWidth+(field.caret ? 3 : 0)) : 0
            toY: Math.round((field.height-caret.height)/2)
            still: field.d.reduced
        }
        width: 3
        height: field.size*1.05
        color: field.d.ring
    }
}
