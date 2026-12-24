import QtQuick 2.15

Behavior {
    ScaleAnimator {
        duration:180
        easing.type:Easing.OutBack
        easing.overshoot:0.8
    }
}
