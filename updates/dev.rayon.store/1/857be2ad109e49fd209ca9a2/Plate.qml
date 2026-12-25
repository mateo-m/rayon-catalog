import QtQuick 2.15
import "motion.js" as Motion

// The surface of a Shape. It crosses from its old colour to the new one on the drawing thread.
Rectangle {
    id: plate
    property var whole
    readonly property bool mixing: mix.running
    // The stronger colour lies on top, because the lower one shows through the smooth edge of the upper one.
    property bool rises: false
    readonly property var under: mixing && rises ? whole.past : whole.now
    readonly property var over: rises ? whole.now : whole.past
    function strength(look) {
        var fill=Qt.lighter(look.color,1), page=Qt.lighter(whole.page,1)
        return fill.a*(Math.abs(fill.r-page.r)+Math.abs(fill.g-page.g)+Math.abs(fill.b-page.b))
    }
    // The animator takes effect a frame after the new colour does, so the old one shows from the start.
    function blend() {
        mix.stop()
        rises=strength(whole.now)>strength(whole.past)
        cover.opacity=rises ? 0 : 1
        mix.start()
    }
    radius: whole.bow
    color: under.color
    border.width: under.line
    border.color: under.edge
    antialiasing: true
    Rectangle {
        id: cover
        anchors.fill: parent
        visible: plate.mixing
        radius: parent.radius
        color: plate.over.color
        border.width: plate.over.line
        border.color: plate.over.edge
        antialiasing: true
    }
    OpacityAnimator {
        id: mix
        target: cover
        from: plate.rises ? 0 : 1
        to: plate.rises ? 1 : 0
        duration: Motion.duration
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.fade(plate.whole.blend[0],plate.whole.blend[1])
    }
}
