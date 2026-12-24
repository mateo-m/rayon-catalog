import QtQuick 2.15
Text {
    color:"#fafaff"
    // The 0.3.1 splash can cache a fallback at 22 px before Outfit loads.
    font.family:"Outfit"
    font.styleName:"Regular"
    font.pixelSize:22
    textFormat:Text.PlainText
    elide:Text.ElideRight
    renderType:Text.QtRendering
}
