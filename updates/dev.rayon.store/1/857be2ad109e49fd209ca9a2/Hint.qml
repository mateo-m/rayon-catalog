import QtQuick 2.15

Row {
    id: hint
    property var d
    property string button
    property var arrows: []
    property string action
    property color ink: d.muted
    property color key: d.fill
    property alias still: words.still
    spacing: 12

    Rectangle {
        width: Math.max(36, keys.width+24)
        height: 36
        radius: 18
        color: hint.key
        antialiasing: true
        Row {
            id: keys
            anchors.centerIn: parent
            spacing: 4
            Label { visible:!!hint.button; d:hint.d; face:"strong"; text:hint.button; font.pixelSize:hint.d.small-2; color:hint.ink }
            Repeater {
                model: hint.arrows
                Glyph { name:modelData; width:20; color:hint.ink }
            }
        }
    }
    Morph {
        id: words
        anchors.verticalCenter: parent.verticalCenter
        d: hint.d
        text: hint.action
        size: hint.d.small
        color: hint.ink
    }
}
