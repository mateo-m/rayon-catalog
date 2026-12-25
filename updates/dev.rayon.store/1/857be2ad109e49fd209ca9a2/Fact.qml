import QtQuick 2.15

// A gray name on the left and its value on the right.
Item {
    id: fact
    property var d
    property string name
    property string value
    property bool ruled: false
    height: amount.height+(ruled ? 16 : 0)
    Rectangle { visible:fact.ruled; width:parent.width; height:2; color:fact.d.rule }
    Label { id:caption; y:amount.y; d:fact.d; font.pixelSize:fact.d.small+1; color:fact.d.muted; text:fact.name }
    Label {
        id: amount
        y: fact.ruled ? 16 : 0
        x: caption.implicitWidth+24
        width: parent.width-x
        horizontalAlignment: Text.AlignRight
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        maximumLineCount: 10
        d: fact.d
        face: "strong"
        font.pixelSize: fact.value.length*13>2*width ? fact.d.small-3 : fact.d.small+1
        text: fact.value
    }
}
