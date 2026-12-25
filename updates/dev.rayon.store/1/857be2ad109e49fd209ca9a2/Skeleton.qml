import QtQuick 2.15

Rectangle {
    id: bone
    property bool reduced: false
    radius: Math.min(8, height / 2)
    property color tint: "#2a2b2f"
    color: tint
    antialiasing: true
    SequentialAnimation on opacity {
        running: bone.visible && !bone.reduced
        loops: Animation.Infinite
        OpacityAnimator { from: 1; to: 0.56; duration: 900; easing.type: Easing.InOutSine }
        OpacityAnimator { from: 0.56; to: 1; duration: 900; easing.type: Easing.InOutSine }
        onStopped: bone.opacity = 1
    }
}
