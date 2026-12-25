import QtQuick 2.15

Item {
    id: activity
    property real progress: -1
    property color tint: "white"
    property bool reduced: false
    // Its spokes stay once they are built.
    property bool ready: false
    width: 32
    height: 32

    Item {
        visible: activity.progress < 0
        onVisibleChanged: if (visible) activity.ready=true
        Component.onCompleted: if (visible) activity.ready=true
        anchors.centerIn: parent
        width: parent.height
        height: width
        Repeater {
            model: activity.ready ? 10 : 0
            Item {
                anchors.fill: parent
                rotation: index * 36
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width * 0.105
                    height: parent.height * 0.29
                    radius: width / 2
                    color: activity.tint
                    opacity: 0.19 + index * 0.09
                }
            }
        }
        RotationAnimator on rotation {
            running: activity.visible && activity.progress < 0 && !activity.reduced
            from: 0
            to: 360
            duration: 850
            loops: Animation.Infinite
        }
    }
    Item {
        visible: activity.progress >= 0
        anchors.centerIn: parent
        width: parent.width
        height: 8
        Rectangle { anchors.fill: parent; radius: 4; color: activity.tint; opacity: 0.22 }
        Shape {
            box: Qt.rect(0,0,parent.width*Math.max(0,Math.min(1,activity.progress)),8)
            radius: 4
            color: activity.tint
            still: activity.progress<=0 || activity.reduced
        }
    }
}
