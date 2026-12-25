import QtQuick 2.15
import "motion.js" as Motion

// Shows its content only inside a Shape that moves and grows. Declare it in that Shape; the content stands still.
// Qt cannot resize a window on the drawing thread, so one cuts at the right and bottom and one at the left and top.
Item {
    id: mask
    property var whole
    default property alias content: sheet.data
    property var legs: null
    property var across: Motion.straight
    property var down: Motion.straight
    property var wider: Motion.straight
    property var taller: Motion.straight
    Component.onCompleted: {
        whole.mask=mask
        hold()
    }

    function put(x,y,w,h) {
        ends.x=w-ends.width
        ends.y=h-ends.height
        starts.x=ends.width-w
        starts.y=ends.height-h
        sheet.x=-x
        sheet.y=-y
    }
    function hold() {
        var box=whole.box
        run.stop()
        put(box.x,box.y,box.width,box.height)
    }
    // Takes the legs of the shape itself, so that the movements cancel out and the content stays in place.
    function follow() {
        run.stop()
        legs={x:whole.legs.x, y:whole.legs.y, wide:whole.wide, tall:whole.tall}
        put(legs.x.from,legs.y.from,legs.wide.from,legs.tall.from)
        across=Motion.curve(legs.x.push)
        down=Motion.curve(legs.y.push)
        wider=Motion.curve(legs.wide.push)
        taller=Motion.curve(legs.tall.push)
        run.start()
    }
    ParallelAnimation {
        id: run
        XAnimator {
            target: ends
            from: mask.legs ? mask.legs.wide.from-ends.width : 0
            to: mask.legs ? mask.legs.wide.to-ends.width : 0
            duration: Motion.duration
            easing.type: Easing.Bezier
            easing.bezierCurve: mask.wider
        }
        YAnimator {
            target: ends
            from: mask.legs ? mask.legs.tall.from-ends.height : 0
            to: mask.legs ? mask.legs.tall.to-ends.height : 0
            duration: Motion.duration
            easing.type: Easing.Bezier
            easing.bezierCurve: mask.taller
        }
        XAnimator {
            target: starts
            from: mask.legs ? ends.width-mask.legs.wide.from : 0
            to: mask.legs ? ends.width-mask.legs.wide.to : 0
            duration: Motion.duration
            easing.type: Easing.Bezier
            easing.bezierCurve: mask.wider
        }
        YAnimator {
            target: starts
            from: mask.legs ? ends.height-mask.legs.tall.from : 0
            to: mask.legs ? ends.height-mask.legs.tall.to : 0
            duration: Motion.duration
            easing.type: Easing.Bezier
            easing.bezierCurve: mask.taller
        }
        XAnimator {
            target: sheet
            from: mask.legs ? -mask.legs.x.from : 0
            to: mask.legs ? -mask.legs.x.to : 0
            duration: Motion.duration
            easing.type: Easing.Bezier
            easing.bezierCurve: mask.across
        }
        YAnimator {
            target: sheet
            from: mask.legs ? -mask.legs.y.from : 0
            to: mask.legs ? -mask.legs.y.to : 0
            duration: Motion.duration
            easing.type: Easing.Bezier
            easing.bezierCurve: mask.down
        }
    }
    Item {
        id: ends
        width: 1280
        height: 720
        clip: true
        Item {
            id: starts
            width: 1280
            height: 720
            clip: true
            Item { id:sheet }
        }
    }
}
