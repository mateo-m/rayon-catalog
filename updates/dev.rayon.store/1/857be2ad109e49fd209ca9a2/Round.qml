import QtQuick 2.15

// A round icon: a glyph, a picture or a letter.
Rectangle {
    id: badge
    property string glyph
    property string letter
    property url picture
    width: 44
    height: width
    radius: width/2
    antialiasing: true
    Glyph { visible:!!badge.glyph; anchors.centerIn:parent; width:parent.width*0.56; name:badge.glyph; weight:3.2; color:"#ffffff" }
    Label {
        visible: !!badge.letter
        anchors.centerIn: parent
        color: "#ffffff"
        font.pixelSize: badge.width*0.5
        text: badge.letter
    }
    Image { visible:source!=""; anchors.centerIn:parent; width:parent.width*0.72; height:width; source:badge.picture; sourceSize:Qt.size(180,180) }
}
