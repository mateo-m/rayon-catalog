import QtQuick 2.15
import QtQuick.Window 2.15

// Cross-fades the two themes on the drawing thread. Recolouring the app takes long on the Freebox, so a picture of it
// in each theme is taken once nothing moves. A change then only fades from one to the other, and the app follows below.
Item {
    id: veil
    property Item scene
    property var theme
    // Set where the theme can change next and nothing else in view does.
    property bool armed: false
    // Counts from 1 while the pictures are taken: the theme in use, then the other one.
    property int step: 0
    property bool ready: false
    property bool fading: false
    // Qt could not take a picture, so the theme changes without the fade.
    property bool blind: false
    // The theme in use when the pictures were started.
    property int first: 0
    property int next: 0
    readonly property int chosen: visible ? next : theme.index
    readonly property bool wanting: armed && !ready && !blind && !visible && theme.painted>=theme.parts
    visible: step>0 || fading

    onArmedChanged: if (!armed) {
        settle()
        drop()
    }
    function prime() { if (wanting) start(theme.index) }
    function start(index) {
        first=theme.index
        next=index
        theme.changing=true
        step=1
        shoot(first)
    }
    function shoot(index) {
        var picture=index ? dark : light
        picture.sourceItem=scene
        picture.scheduleUpdate()
        missed.restart()
    }
    function taken() {
        if (!step) return
        missed.stop()
        if (step===1) {
            step=2
            theme.index=1-first
            shoot(1-first)
            return
        }
        ready=fading=true
        step=0
        rest()
    }
    function take(index) {
        if (blind) theme.index=index
        else if (step) next=index
        else if (ready) {
            theme.changing=fading=true
            next=index
        } else start(index)
    }
    function rest() { if (fading && !blend.running) settle() }
    // The app takes the new theme and shows again, in one frame.
    function settle() {
        if (!visible) return
        missed.stop()
        theme.index=next
        fading=false
        step=0
        landed.enabled=true
        Window.window.update()
        if (!armed) drop()
    }
    function drop() {
        ready=blind=false
        light.sourceItem=dark.sourceItem=null
    }
    // Parts that move with their size find their new place in the first frame.
    Connections {
        id: landed
        target: veil.Window.window
        enabled: false
        function onFrameSwapped() {
            landed.enabled=false
            if (!veil.visible) veil.theme.changing=false
        }
    }
    // Qt does not report a picture it could not take.
    Timer {
        id: missed
        interval: 500
        onTriggered: {
            veil.settle()
            veil.blind=true
        }
    }
    // A picture is taken while it is too faint to see, or below one that covers it.
    ShaderEffectSource {
        id: light
        anchors.fill: parent
        live: false
        opacity: veil.step===1 ? 0.004 : 1
        onScheduledUpdateCompleted: veil.taken()
    }
    ShaderEffectSource {
        id: dark
        anchors.fill: parent
        live: false
        opacity: veil.step===1 || veil.step===2 && !veil.first ? 0.004 : veil.step ? 1 : veil.next
        Soft on opacity { id:blend; time:160; enabled:veil.fading; onRunningChanged:if (!running) Qt.callLater(veil.rest) }
        onScheduledUpdateCompleted: veil.taken()
    }
}
