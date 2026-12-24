import QtQuick 2.15

Item {
    id:panel
    property bool shown:false
    property bool reduced:false
    property real offset:24
    enabled:shown
    visible:shown || fade.running
    x:shown || reduced ? 0 : offset
    opacity:shown ? 1 : 0
    Behavior on x {
        enabled:!panel.reduced
        XAnimator {
            duration:panel.shown?200:140
            easing.type:Easing.Bezier
            easing.bezierCurve:[0.23,1,0.32,1,1,1]
        }
    }
    Behavior on opacity {
        OpacityAnimator {
            id:fade
            duration:panel.reduced?120:panel.shown?200:140
            easing.type:Easing.Bezier
            easing.bezierCurve:[0.23,1,0.32,1,1,1]
        }
    }
}
