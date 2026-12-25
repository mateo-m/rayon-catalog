import QtQuick 2.15

// The mark of what has the focus. It travels to the next target and takes its shape.
Shape {
    id: marker
    property var d
    property rect target
    property bool shown: false
    // Vanishes at once, and comes back after what travels has arrived.
    property bool away: false
    property bool late: false
    property bool gone: true
    property bool lit: false
    property bool cut: false
    opacity: lit ? 1 : 0
    page: d.canvas
    plain: d.changing
    visible: !away && (shown || fade.running)

    // From hidden it fades in on its target. Nothing on screen connects the two places.
    function place() {
        cut=away || d.reduced
        lit=shown && !away
        if (!lit) return
        still=gone || d.reduced
        // The target can change just after the mark shows, for the same key.
        if (gone) Qt.callLater(arrive)
        box=target
        still=Qt.binding(function() { return d.reduced })
    }
    function arrive() { if (lit) gone=false }
    onTargetChanged: place()
    onShownChanged: place()
    onAwayChanged: {
        if (away) late=gone=true
        place()
    }
    Component.onCompleted: place()
    Fade on opacity {
        id: fade
        enabled: !marker.cut
        rise: marker.late ? [0.9,0.99] : [0,0.85]
        onRunningChanged: if (!running) {
            if (marker.lit) marker.late=false
            if (!marker.shown) marker.gone=true
        }
    }
}
