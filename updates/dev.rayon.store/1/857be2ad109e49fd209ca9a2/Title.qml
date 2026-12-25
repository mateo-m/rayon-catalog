import QtQuick 2.15

// A name on one large line, or on two smaller ones.
Label {
    id: title
    property int size: 54
    property int compact: 38
    face: "display"
    wrapMode: Text.Wrap
    maximumLineCount: 2
    leading: 1.12
    font.pixelSize: measure.advanceWidth>width ? compact : size
    TextMetrics {
        id: measure
        font.family: title.d.display
        font.pixelSize: title.size
        text: title.text
    }
}
