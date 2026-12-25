import QtQuick 2.15

Text {
    property var d
    property string face: "text"
    property real leading: 0
    color: d ? d.ink : "#ffffff"
    font.family: d ? d[face] : "Rayon Figtree Bold"
    font.pixelSize: d ? d.body : 24
    textFormat: Text.PlainText
    elide: Text.ElideRight
    lineHeightMode: leading ? Text.FixedHeight : Text.ProportionalHeight
    lineHeight: leading ? font.pixelSize*leading : 1
    renderType: Text.QtRendering
}
