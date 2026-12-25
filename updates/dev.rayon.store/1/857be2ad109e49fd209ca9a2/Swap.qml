import QtQuick 2.15

// Content that follows a selection. It arrives from the side the selection moved to.
Item {
    id: swap
    property var d
    property int position: 0
    property int last: 0
    onPositionChanged: {
        if (visible && !d.reduced) {
            enter.stop()
            // The animators take effect a frame later, so the content waits where it starts.
            y=slide.from=position>last ? 28 : -28
            opacity=0
            enter.start()
        }
        last=position
    }
    ParallelAnimation {
        id: enter
        YAnimator {
            id: slide
            target: swap
            to: 0
            duration: 350
            easing.type: Easing.Bezier
            easing.bezierCurve: [0.25,0.3,0.15,1,1,1]
        }
        OpacityAnimator { target:swap; from:0; to:1; duration:130 }
    }
}
