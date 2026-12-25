import QtQuick 2.15
import "motion.js" as Motion

// Moves one property of an item on the drawing thread. The property itself changes once the move ends.
// GlideScale adds the animator. Places move with Travel.
Behavior {
    id: glide
    // Empty until the first movement, because most of these never move.
    property var leg: null
    readonly property real from: leg ? leg.from : 0
    property var bend: Motion.straight
    // The first value is a starting place, not a movement.
    property bool ready: false
    Component.onCompleted: ready=true
    onTargetValueChanged: {
        if (!enabled || !ready) {
            if (leg) leg=null
            return
        }
        leg=Motion.aim(leg || Motion.rest(targetProperty.object[targetProperty.name]),targetValue)
        // Setting a curve is the slowest part of a movement, even when it is the same one.
        var next=Motion.curve(leg.push)
        if (next!==bend) bend=next
    }
}
