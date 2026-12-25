import QtQuick 2.15

// One line of a list: a source, or a setting with its value.
Item {
    id: line
    property var d
    property var source: null
    property string title
    property string value
    property bool stepped: false
    property bool toggle: false
    property bool on: false
    property bool busy: false
    property bool ruled: false
    height: 72
    Rectangle { visible:line.ruled; x:24; y:parent.height+3; width:parent.width-48; height:2; color:line.d.rule }
    SourceIcon { id:icon; visible:!!line.source; x:16; anchors.verticalCenter:parent.verticalCenter; d:line.d; source:line.source || ({}) }
    Label {
        x: line.source ? 76 : 24
        width: parent.width-x-24-(side.width ? side.width+20 : 0)
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        d: line.d
        face: "strong"
        text: line.title
    }
    Row {
        id: side
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Glyph { visible:line.stepped; anchors.verticalCenter:parent.verticalCenter; width:24; name:"left"; weight:3; color:line.d.muted }
        Label { visible:!!line.value; anchors.verticalCenter:parent.verticalCenter; d:line.d; color:line.d.muted; text:line.value }
        Glyph { visible:line.stepped; anchors.verticalCenter:parent.verticalCenter; width:24; name:"right"; weight:3; color:line.d.muted }
        Activity { visible:line.busy; width:34; height:34; tint:line.d.ink; reduced:line.d.reduced }
        Rectangle {
            visible: line.toggle
            width: 68
            height: 40
            radius: 20
            color: line.d.dark ? "#6d7078" : "#8a8f98"
            antialiasing: true
            Rectangle {
                anchors.fill: parent
                radius: 20
                color: line.d.good
                antialiasing: true
                opacity: line.on ? 1 : 0
                Soft on opacity { enabled:!line.d.reduced; time:120 }
            }
            Rectangle {
                id: knob
                width: 32
                height: 32
                radius: 16
                antialiasing: true
                Travel { item: knob; toX: line.on ? 32 : 4; toY: 4; still: line.d.reduced }
            }
        }
    }
}
