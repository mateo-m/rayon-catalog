import QtQuick 2.15

// A part that moves on the drawing thread. Its own x, y and scale trail behind, so read toX, toY and toScale.
Item {
    id: glider
    property real toX: 0
    property real toY: 0
    property real toScale: 1
    // Jumps to its next place.
    property bool still: false
    readonly property alias moving: run.running
    transformOrigin: Item.TopLeft
    Travel { id:run; item:glider; toX:glider.toX; toY:glider.toY; toScale:glider.toScale; still:glider.still }
}
