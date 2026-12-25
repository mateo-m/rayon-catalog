import QtQuick 2.15
import "motion.js" as Motion

// Moves an item on the drawing thread, in one animation for both directions and the scale. With one for each,
// they can end a frame apart, and Qt then draws the item at its old place in between.
// The item's own x, y and scale trail behind.
ParallelAnimation {
    id: travel
    property Item item
    property real toX: 0
    property real toY: 0
    property real toScale: 1
    // Jumps to its next place.
    property bool still: false
    // Empty until the first movement, because most of these never move.
    property var legs: null
    // The first place is a start, not a movement.
    property bool ready: false
    property var across: Motion.straight
    property var down: Motion.straight
    property var size: Motion.straight
    onToXChanged: go()
    onToYChanged: go()
    onToScaleChanged: go()
    Component.onCompleted: {
        ready=true
        put(toX,toY,toScale)
    }
    function put(x,y,scale) {
        item.x=x
        item.y=y
        item.scale=scale
    }
    // Moves in step with other parts, from the same moment.
    function send(x,y,now) {
        var was=ready
        ready=false
        toX=x
        toY=y
        ready=was
        go(now)
    }
    function go(now) {
        if (!ready) return
        if (still) {
            stop()
            legs=null
            put(toX,toY,toScale)
            return
        }
        var was=legs || {x:Motion.rest(item.x), y:Motion.rest(item.y), scale:Motion.rest(item.scale)}
        var next={
            x: Motion.aim(was.x,toX,now),
            y: Motion.aim(was.y,toY,now),
            scale: Motion.aim(was.scale,toScale,now)
        }
        stop()
        legs=next
        // The animators take effect a frame later, so the item waits where it starts.
        put(next.x.from,next.y.from,next.scale.from)
        // Setting a curve is the slowest part of a movement, even when it is the same one.
        var bend=Motion.curve(next.x.push)
        if (bend!==across) across=bend
        bend=Motion.curve(next.y.push)
        if (bend!==down) down=bend
        bend=Motion.curve(next.scale.push)
        if (bend!==size) size=bend
        start()
    }
    XAnimator { target:travel.item; from:travel.legs ? travel.legs.x.from : 0; to:travel.legs ? travel.legs.x.to : 0; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:travel.across }
    YAnimator { target:travel.item; from:travel.legs ? travel.legs.y.from : 0; to:travel.legs ? travel.legs.y.to : 0; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:travel.down }
    ScaleAnimator { target:travel.item; from:travel.legs ? travel.legs.scale.from : 1; to:travel.legs ? travel.legs.scale.to : 1; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:travel.size }
}
