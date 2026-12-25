import QtQuick 2.15
import "motion.js" as Motion

// A quarter of a Shape: a window that shows one corner of a much larger rounded rectangle.
// The window and the rectangle slide apart when the shape grows. Its corner scales to change its radius.
Item {
    id: quarter
    property var whole
    property bool east: false
    property bool low: false
    readonly property alias running: run.running
    width: 640
    height: 360
    clip: true

    function hold(w,h) {
        x=east ? w/2 : w/2-width
        y=low ? h/2 : h/2-height
        sheet.x=east ? w/2-sheet.width : width-w/2
        sheet.y=low ? h/2-sheet.height : height-h/2
        sheet.scale=1
    }
    // The animators take effect a frame later, so everything waits where it starts.
    function grow(w,h,curlFrom,curlTo) {
        run.stop()
        hold(w.to,h.to)
        slideX.to=x
        slideY.to=y
        sheetX.to=sheet.x
        sheetY.to=sheet.y
        curl.to=curlTo
        hold(w.from,h.from)
        slideX.from=x
        slideY.from=y
        sheetX.from=sheet.x
        sheetY.from=sheet.y
        sheet.scale=curl.from=curlFrom
        var next=Motion.curve(w.push)
        if (next!==across) across=next
        next=Motion.curve(h.push)
        if (next!==down) down=next
        run.start()
    }
    property var across: Motion.curve(0)
    property var down: Motion.curve(0)
    function stop() { run.stop() }
    function blend() { sheet.blend() }

    ParallelAnimation {
        id: run
        XAnimator { id:slideX; target:quarter; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:quarter.across }
        YAnimator { id:slideY; target:quarter; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:quarter.down }
        XAnimator { id:sheetX; target:sheet; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:quarter.across }
        YAnimator { id:sheetY; target:sheet; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:quarter.down }
        // With the height, so that the ends of a line stay round while it becomes a button.
        ScaleAnimator { id:curl; target:sheet; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:quarter.down }
    }
    Plate {
        id: sheet
        whole: quarter.whole
        width: 1750
        height: 1050
        transformOrigin: quarter.east ? quarter.low ? Item.BottomRight : Item.TopRight : quarter.low ? Item.BottomLeft : Item.TopLeft
    }
}
