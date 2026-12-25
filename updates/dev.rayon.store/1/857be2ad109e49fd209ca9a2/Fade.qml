import QtQuick 2.15
import "motion.js" as Motion

// Fades an item on the drawing thread while the spring covers a part of its way: all of it is [0, 1].
Behavior {
    id: fade
    property var rise: [0,0.85]
    property var fall: [0,0.85]
    property alias running: run.running
    property var leg: null
    readonly property real from: leg ? leg.from : 0
    property var span: rise
    // The first value is a starting place, not a movement.
    property bool ready: false
    Component.onCompleted: ready=true
    onTargetValueChanged: {
        if (!enabled || !ready) {
            if (leg) leg=null
            return
        }
        var was=leg ? leg.from+(leg.to-leg.from)*Motion.faded(span[0],span[1],Motion.done(leg,Motion.duration)) :
            targetProperty.object[targetProperty.name]
        var next=targetValue>was ? rise : fall
        if (next!==span) span=next
        leg={from:was,to:targetValue,start:Motion.next()}
    }
    OpacityAnimator { id:run; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:Motion.fade(fade.span[0],fade.span[1]); from:fade.from }
}
