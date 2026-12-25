import QtQuick 2.15
import "motion.js" as Motion

Glide {
    id: glide
    property alias running: run.running
    ScaleAnimator { id:run; duration:Motion.duration; easing.type:Easing.Bezier; easing.bezierCurve:glide.bend; from:glide.from }
}
