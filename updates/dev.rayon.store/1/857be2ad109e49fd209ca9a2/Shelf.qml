import QtQuick 2.15

// A titled row of tiles that runs off the right edge of the screen.
Item {
    id: shelf
    property var d
    property string title
    property var items: []
    property int column: 0
    property bool active: false
    // The first tile in view. The row keeps its place while the focus is elsewhere.
    property int first: 0
    readonly property real spot: 54+(column-first)*240
    width: 1280
    height: 244
    function follow() {
        // The column of another row is out of range here for a moment.
        if (active && column>=0 && column<items.length) first=Math.max(0,Math.min(items.length-5,Math.max(column-4,Math.min(column,first))))
    }
    function tile() { return list.itemAtIndex(column) }
    onColumnChanged: follow()
    onActiveChanged: follow()
    onItemsChanged: follow()

    Label {
        x: 54
        width: 1172
        d: shelf.d
        face: "strong"
        text: shelf.title
    }
    // The list jumps to its new place, and this slides from the old one to it.
    Glider {
        toY: 50
        width: parent.width
        height: 168
        toX: -shelf.first*240
        still: shelf.d.reduced
        ListView {
            id: list
            x: shelf.first*240
            width: parent.width
            height: 168
            orientation: ListView.Horizontal
            interactive: false
            spacing: 26
            leftMargin: 54
            rightMargin: 54
            // Draws what is still on its way out.
            displayMarginBeginning: 480
            displayMarginEnd: 480
            cacheBuffer: 240
            highlightFollowsCurrentItem: false
            model: shelf.items.length
            contentX: shelf.first*240-54
            delegate: Tile {
                d: shelf.d
                item: shelf.items[index] || ({})
                chosen: shelf.active && shelf.column===index
                z: chosen ? 1 : 0
            }
        }
    }
}
