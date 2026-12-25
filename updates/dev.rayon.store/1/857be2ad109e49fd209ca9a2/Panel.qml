import QtQuick 2.15

// One page of a space. The page that leaves and the one that arrives cross in the same direction.
Glider {
    id: panel
    property var d
    property bool shown: false
    // Where the page waits while hidden: -1 is left, 1 is right.
    property int side: 1
    property int shift: 120
    // The turn of this page when the parts out of view take a new theme.
    property alias turn: look.turn
    readonly property alias look: look
    Look { id:look; theme:panel.d; seen:panel.visible }
    still: d.reduced
    enabled: shown
    visible: shown || fade.running
    toX: shown || d.reduced ? 0 : side*shift
    opacity: shown ? 1 : 0
    Soft on opacity { id:fade }
}
