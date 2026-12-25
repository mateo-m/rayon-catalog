import QtQuick 2.15

// The name of one key.
Label {
    id: letter
    property var board
    property int index: -1
    readonly property rect box: board.place(Math.max(0,index))
    visible: index>=0
    x: box.x+10
    y: box.y
    width: box.width-20
    height: box.height
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    d: board.d
    face: "strong"
    text: board.name(index)
    font.pixelSize: text.length>1 ? 22 : 30
    fontSizeMode: Text.HorizontalFit
    minimumPixelSize: 15
}
