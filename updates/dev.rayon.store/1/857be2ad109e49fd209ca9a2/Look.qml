import QtQuick 2.15

// The colours of one part of the app. A theme change recolours what is in view first, so that it shows sooner.
Palette {
    property var theme
    property bool seen: false
    // Its turn among the parts out of view.
    property int turn: 1
    readonly property int chosen: theme.index
    readonly property bool due: theme.painted>=turn
    reduced: theme.reduced
    changing: theme.changing
    onSeenChanged: if (seen) take()
    onChosenChanged: if (seen) take()
    onDueChanged: if (due) take()
    Component.onCompleted: take()
    function take() { index=theme.index }
}
