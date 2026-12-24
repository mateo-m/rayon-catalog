import QtQuick 2.15

Rectangle {
    property color tint:"#36384a"
    property real strength:0.65
    radius:24
    color:Qt.rgba(tint.r,tint.g,tint.b,strength)
    border.width:1
    border.color:strength>0.75?"#66ffffff":"#2affffff"
}
