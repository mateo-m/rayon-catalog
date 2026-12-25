import QtQuick 2.15

// The keys for a search or for the address of a source, with the mark of the one in focus.
Item {
    id: keys
    property var board
    property bool searching: false
    property var letters: []
    readonly property var d: board.d
    readonly property bool shown: board.editing && board.searching===searching
    readonly property int columns: searching ? 6 : 10
    readonly property int marked: shown ? board.pos : -1
    property int before: -1
    // The letters inside the mark have a copy in its colour. The last few keys are enough, even when it moves fast.
    property var inked: []
    onMarkedChanged: {
        var from=place(Math.max(0,before<0 ? marked : before)), to=place(Math.max(0,marked))
        var x=Math.min(from.x,to.x), y=Math.min(from.y,to.y), r=Math.max(from.x+from.width,to.x+to.width), b=Math.max(from.y+from.height,to.y+to.height)
        var near=[]
        for (var i=0;i<letters.length;i++) {
            var box=place(i)
            if (box.x<r && box.x+box.width>x && box.y<b && box.y+box.height>y) near.push(i)
        }
        // A jump to the other side of the keys passes too many of them.
        if (near.length>4) near=[marked]
        var next=inked.slice()
        near.forEach(function(i) {
            if (next.indexOf(i)>=0) return
            // Takes the copy that waited longest.
            while (near.indexOf(next[turn])>=0) turn=(turn+1)%8
            next[turn]=i
            turn=(turn+1)%8
        })
        inked=next
        before=marked
    }
    property int turn: 0
    Component.onCompleted: before=marked
    function name(index) { return board.host.t(letters[index] || "") }
    function place(index) {
        if (searching && index>=36) return Qt.rect((index-36)*148,404,140,60)
        return Qt.rect(index%columns*(searching ? 74 : 116),Math.floor(index/columns)*(searching ? 66 : 68),searching ? 66 : 108,60)
    }

    Repeater {
        model: keys.letters.length
        Rectangle {
            readonly property rect box: keys.place(index)
            visible: (keys.letters[index] || "").length>1
            x: box.x
            y: box.y
            width: box.width
            height: box.height
            radius: 30
            color: !keys.searching && index===keys.letters.length-1 ? keys.d.tint : keys.d.fill
            antialiasing: true
        }
    }
    Repeater {
        model: keys.letters.length
        Letter { board:keys; index:modelData; color:!keys.searching && index===keys.letters.length-1 ? keys.d.link : keys.d.ink }
    }
    Marker {
        id: mark
        readonly property int at: Math.max(0,keys.marked)
        d: keys.d
        shown: keys.shown
        target: keys.place(at)
        radius: keys.name(at).length>1 ? 30 : 20
        color: keys.d.focus
        Mask {
            whole: mark
            Repeater {
                model: 8
                Letter { board:keys; index:keys.inked[modelData]===undefined ? -1 : keys.inked[modelData]; color:keys.d.focusInk }
            }
        }
    }
}
