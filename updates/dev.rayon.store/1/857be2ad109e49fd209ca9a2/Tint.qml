import QtQuick 2.15
import "motion.js" as Motion

// A label that crosses from one colour to the next.
Label {
    id: tint
    property color last
    property var start: ({at:1})
    Component.onCompleted: last=color
    onColorChanged: {
        if (visible && !d.reduced && !d.changing) {
            // A change during another one starts from the colour in view.
            before.color=Motion.mixed(before.color,last,Motion.done({start:start},fade.duration))
            start=Motion.next()
            // The animator takes effect a frame after the new colour does, so the old one covers it from the start.
            fade.stop()
            before.opacity=1
            fade.start()
        } else start={at:1}
        last=color
    }
    Label {
        id: before
        visible: fade.running
        anchors.fill: parent
        d: tint.d
        face: tint.face
        font.pixelSize: tint.font.pixelSize
        horizontalAlignment: tint.horizontalAlignment
        verticalAlignment: tint.verticalAlignment
        text: visible ? tint.text : ""
    }
    OpacityAnimator { id:fade; target:before; from:1; to:0; duration:120 }
}
