import QtQuick 2.15
import "motion.js" as Motion

// A rounded rectangle that moves, grows and changes colour on the drawing thread.
// Qt can slide and scale an item there but not resize it, so four quarters slide apart while it grows.
// They cost four times the drawing of a plain rectangle, which takes over once the size is settled.
Item {
    id: shape
    property rect box
    property real radius: 0
    property color color: "transparent"
    property int line: 0
    property color edge: "transparent"
    // What it lies on.
    property color page: "white"
    // Jumps to its next box and colour.
    property bool still: false
    // Takes its next colour at once.
    property bool plain: false
    // The part of the movement during which the colour changes.
    property var blend: [0,0.8]
    readonly property bool moving: run.running || growing
    property bool growing: false

    property real bow: radius
    property var now: ({color:"transparent",line:0,edge:"transparent"})
    property var past: now
    // When the last change of colour started, and its part of the movement.
    property var shade: ({start:{at:1}, span:[0,1]})
    // Set by a Mask inside.
    property var mask: null
    property var wide: Motion.rest(0)
    property var tall: Motion.rest(0)
    property var round: Motion.rest(0)

    width: box.width
    height: box.height
    readonly property alias legs: run.legs
    Travel {
        id: run
        item: shape
        still: shape.still || !shape.visible
    }

    // Builds the quarters before the first growth needs them.
    function prepare() { quarters.model=4 }
    function each(act) { for (var i=0;i<4;i++) if (quarters.itemAt(i)) act(quarters.itemAt(i)) }
    function grow() {
        var now=Date.now()
        if (still || !visible) {
            run.send(box.x,box.y)
            wide=Motion.rest(box.width)
            tall=Motion.rest(box.height)
            round=Motion.rest(radius)
            bow=radius
            growing=false
            each(function(quarter) { quarter.stop() })
            if (mask) mask.hold()
            return
        }
        var moved=run.toX!==box.x || run.toY!==box.y
        var grows=wide.to!==box.width || tall.to!==box.height || round.to!==radius
        if (!moved && !grows) return
        if (moved || mask) run.send(box.x,box.y,now)
        wide=Motion.aim(wide,box.width,now)
        tall=Motion.aim(tall,box.height,now)
        round=Motion.aim(round,radius,now)
        if (mask) mask.follow()
        if (!grows) return
        // A corner drawn much larger than its size would look blurred, so a line borrows the corners of the button.
        bow=Math.min(round.from,round.to)<4 ? Math.max(round.from,round.to) : round.to
        prepare()
        growing=true
        each(function(quarter) { quarter.grow(wide,tall,round.from/bow,round.to/bow) })
    }
    function rest() {
        if (!growing || quarters.itemAt(3).running) return
        growing=false
        bow=radius
    }
    function paint() {
        // As text, because an object would keep following the property.
        var next={color:String(color),line:line,edge:String(edge)}
        if (next.color===now.color && next.line===now.line && next.edge===now.edge) return
        // A change during another one starts from the colour in view.
        var t=Motion.faded(shade.span[0],shade.span[1],Motion.done(shade,Motion.duration))
        past=t>=1 ? now : {
            color: String(Motion.mixed(past.color,now.color,t)),
            line: Math.max(past.line,now.line),
            edge: String(Motion.mixed(past.edge,now.edge,t))
        }
        now=next
        if (still || plain || !visible) {
            shade={start:{at:1}, span:blend}
            return
        }
        shade={start:Motion.next(), span:blend}
        if (growing) each(function(quarter) { quarter.blend() })
        else plate.blend()
    }
    onBoxChanged: grow()
    onRadiusChanged: grow()
    // Several of these can change together.
    function mark() {
        if (plain) paint()
        else Qt.callLater(paint)
    }
    onColorChanged: mark()
    onLineChanged: mark()
    onEdgeChanged: mark()
    Component.onCompleted: {
        grow()
        paint()
    }

    Plate { id:plate; anchors.fill:parent; visible:!shape.growing; whole:shape }
    Repeater {
        id: quarters
        model: 0
        Quarter {
            whole: shape
            east: index%2
            low: index>1
            visible: shape.growing
            onRunningChanged: if (!running) Qt.callLater(shape.rest)
        }
    }
}
