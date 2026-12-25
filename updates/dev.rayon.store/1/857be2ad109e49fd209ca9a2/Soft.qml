import QtQuick 2.15
import "motion.js" as Motion

// A short even fade on the drawing thread.
Behavior {
    id: soft
    property int time: 130
    property alias running: run.running
    property var leg: null
    readonly property real from: leg ? leg.from : 0
    // The first value is a starting place, not a movement.
    property bool ready: false
    Component.onCompleted: ready=true
    onTargetValueChanged: {
        if (!enabled || !ready) {
            if (leg) leg=null
            return
        }
        var was=leg ? leg.from+(leg.to-leg.from)*Motion.done(leg,time) : targetProperty.object[targetProperty.name]
        leg={from:was,to:targetValue,start:Motion.next()}
    }
    OpacityAnimator { id:run; duration:soft.time; from:soft.from }
}
