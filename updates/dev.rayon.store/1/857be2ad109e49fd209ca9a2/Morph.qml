import QtQuick 2.15
import "motion.js" as Motion

// A short label. When its text changes, shared letters slide to their new place and the others fade.
Item {
    id: morph
    property var d
    property string text
    property string face: "text"
    property int size: d.body
    property color color: d.ink
    property real align: 0
    // Takes its next text at once.
    property bool still: false
    property string last
    property var letters: []
    implicitWidth: word.implicitWidth
    implicitHeight: word.implicitHeight

    onTextChanged: {
        letters=visible && !still && last && text && !d.reduced ? Motion.letters(last,text,function(part) { return ruler.advanceWidth(part) },align) : []
        last=text
        prepare(letters.length)
        for (var i=0;i<letters.length;i++) places.itemAt(i).go(letters[i])
    }
    // The letters stay for the next change, because building them is slow.
    function prepare(count) { if (count>places.count) places.model=count }
    // A change in mid-movement stops the first letter and starts it again.
    function finish() { if (letters.length && !places.itemAt(0).running) letters=[] }
    FontMetrics { id:ruler; font:word.font }
    Tint {
        id: word
        visible: !morph.letters.length
        x: (parent.width-width)*morph.align
        anchors.verticalCenter: parent.verticalCenter
        d: morph.d
        face: morph.face
        font.pixelSize: morph.size
        color: morph.color
        text: morph.text
    }
    // The label can change width while the letters slide, so they count from its anchor.
    Item {
        x: parent.width*morph.align
        Repeater {
            id: places
            model: 0
            Label {
                id: letter
                // Keeps its last text, so that a hidden letter costs nothing.
                property var spot: null
                readonly property alias running: run.running
                visible: !!morph.letters[index]
                y: word.y
                d: morph.d
                face: morph.face
                font.pixelSize: morph.size
                color: morph.color
                text: spot ? spot.text : ""
                function go(next) {
                    run.stop()
                    spot=next
                    // The animators take effect a frame later, so the letter waits where it starts.
                    x=slide.from=next.from
                    slide.to=next.to
                    // New letters appear once the old ones have made room.
                    opacity=fade.from=next.kind>0 ? 0 : 1
                    fade.to=next.kind<0 ? 0 : 1
                    var bend=next.kind>0 ? Motion.fade(0.34,0.95) : Motion.fade(0,0.61)
                    if (bend!==run.bend) run.bend=bend
                    run.start()
                }
                ParallelAnimation {
                    id: run
                    property var bend: Motion.straight
                    onStopped: if (index===0) Qt.callLater(morph.finish)
                    XAnimator {
                        id: slide
                        target: letter
                        duration: 350
                        easing.type: Easing.Bezier
                        easing.bezierCurve: [0.25,0.3,0.15,1,1,1]
                    }
                    OpacityAnimator {
                        id: fade
                        target: letter
                        duration: Motion.duration
                        easing.type: Easing.Bezier
                        easing.bezierCurve: run.bend
                    }
                }
            }
        }
    }
}
