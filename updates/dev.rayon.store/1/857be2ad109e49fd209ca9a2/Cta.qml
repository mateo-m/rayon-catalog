import QtQuick 2.15

Item {
    id: button
    property var d
    property alias text: caption.text
    property bool focused: true
    property bool danger: false
    readonly property color color: !focused ? d.fill : danger ? d.danger : d.focus
    // The part of the item that the button covers.
    property rect plate: Qt.rect(0,0,width,height)
    property bool still: false
    implicitWidth: caption.implicitWidth+72
    implicitHeight: 68
    Shape {
        id: ground
        box: button.plate
        radius: 34
        color: button.color
        page: button.d.canvas
        still: button.still || button.d.reduced || button.d.changing
    }
    Glider {
        toX: button.plate.x+button.plate.width/2
        toY: button.plate.height/2
        still: ground.still
        Morph {
            id: caption
            still: ground.still
            anchors.centerIn: parent
            d: button.d
            face: "strong"
            align: 0.5
            color: button.focused ? button.d.focusInk : button.d.ink
        }
    }
}
