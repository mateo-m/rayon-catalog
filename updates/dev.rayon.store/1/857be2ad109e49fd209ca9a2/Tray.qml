import QtQuick 2.15
import "motion.js" as Motion

// A card over the page for progress, results, questions and errors.
// It grows out of the button that opened it, or rises from the edge. Each step resizes it in place.
Item {
    id: tray
    property var host
    // The button the tray belongs to, when it is on screen.
    property Item source: null
    readonly property alias d: look
    Look { id:look; theme:tray.host.design; seen:tray.visible; turn:7 }
    function prepare() { card.prepare() }
    // An app page is in view, and the card does not hold its first two steps yet.
    readonly property bool stale: !visible && host.screen==="confirm" && !!host.current.file && (app!==host.current || step!=="working")
    function fill() {
        app=host.current
        step="working"
        front.fill(step)
        var other=turn ? first : second
        other.fill("ready")
    }
    readonly property bool open: host.tray

    // The card is over the page, or on its way there. It stays present until it is back.
    property bool up: false
    property bool present: false
    property bool still: false
    // True in the moment a closing card can still lose its button.
    property bool leaving: false
    // The app this is about. The focus can move on while the tray is closed.
    property var app: ({})
    visible: open || present
    property var origin: null
    property Item lifted: null
    onOpenChanged: follow()
    onLiveChanged: follow()
    onVisibleChanged: follow()
    function follow() {
        if (live && live!==step) {
            app=host.current
            if (live==="remove") removed=host.sourceRow
            if (step && settled) turn=1-turn
            step=live
            front.step=live
            front.lay()
        }
        if (!visible || up===open) return
        if (present) {
            if (open) up=true
            lift()
        } else {
            still=true
            lift()
            card.paint()
            still=d.reduced
            present=true
        }
        leaving=!open
        up=open
        Qt.callLater(rest)
    }
    function lift() {
        if (lifted) lifted.opacity=1
        lifted=d.reduced ? null : source
        origin=!lifted ? null : {box:Motion.settled(lifted,tray.parent), color:String(lifted.color), text:lifted.text}
        if (lifted) lifted.opacity=0
    }
    function rest() {
        leaving=false
        settled=up && !d.reduced
        if (up || card.moving || fade.running) return
        if (lifted) lifted.opacity=1
        lifted=null
        present=false
    }
    // The page can change right after the tray starts to close. With no button to return to, it drops below the edge.
    onSourceChanged: if (leaving && lifted && source!==lifted) {
        lifted.opacity=1
        lifted=null
        origin=null
    }

    // Two bodies take turns, so one step fades out while the next fades in.
    property string step: ""
    property int turn: 0
    readonly property Item front: turn ? second : first
    readonly property string live: open ? host.screen : ""
    // Removing a source selects another one while the tray is still leaving.
    property var removed: ({})
    // Steps change without a transition until the card is on its way up.
    property bool settled: false

    readonly property bool installing: ["working","ready","instructions"].indexOf(step)>=0
    readonly property bool asking: host.choices.indexOf(step)>=0
    readonly property bool dangerous: step==="remove" || step==="forget"
    readonly property bool calm: step==="notice" && !host.failure
    readonly property string action: host.t(({
        "ready": host.simulation ? "Simuler l’installation" : "Ouvrir FreeStore",
        "remove": "Retirer",
        "forget": "Oublier",
        "notice": "Retour",
        "instructions": "Retour"
    })[step] || "")

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: !tray.up ? 0 : tray.d.dark ? 0.62 : 0.4
        Fade on opacity { enabled:!tray.still; rise:[0,1]; fall:[0,1] }
    }
    Item {
        id: sheet
        readonly property real full: Math.min(660,tray.front.height+80)
        readonly property rect box: tray.up ? Qt.rect(290,684-full,700,full) : tray.origin ? tray.origin.box : Qt.rect(290,720,700,full)
        width: parent.width
        height: parent.height
        opacity: tray.up || !tray.d.reduced ? 1 : 0
        Soft on opacity { id:fade; enabled:tray.d.reduced; time:120; onRunningChanged:Qt.callLater(tray.rest) }

        Shape {
            id: card
            box: sheet.box
            radius: tray.up || !tray.origin ? 46 : 34
            color: tray.up || !tray.origin ? tray.d.card : tray.origin.color
            blend: tray.up ? [0,0.5] : [0.5,1]
            still: tray.still || tray.d.changing
            onMovingChanged: Qt.callLater(tray.rest)
        }
        // Two windows that slide with the card cut its contents: one at the right and bottom edges, one at the left and top.
        Glider {
            toX: sheet.box.x+sheet.box.width-width
            toY: sheet.box.y+sheet.box.height-height
            still: tray.still
            width: 1280
            height: 720
            clip: true
            Glider {
                toX: width-sheet.box.width
                toY: height-sheet.box.height
                still: tray.still
                width: 1280
                height: 720
                clip: true

                Glider {
                    toX: sheet.box.width/2
                    toY: sheet.box.height/2
                    still: tray.still
                    visible: !!tray.origin
                    opacity: tray.up ? 0 : 1
                    Fade on opacity { enabled:!tray.still; rise:[0.67,1]; fall:[0,0.33] }
                    Label {
                        anchors.centerIn: parent
                        d: tray.d
                        face: "strong"
                        color: tray.d.focusInk
                        text: tray.origin ? tray.origin.text : ""
                    }
                }
                Glider {
                    toX: (sheet.box.width-612)/2
                    still: tray.still
                    width: 612
                    height: 660
                    opacity: tray.up || !tray.origin ? 1 : 0
                    Fade on opacity { enabled:!tray.still; rise:[0.45,0.95]; fall:[0.05,0.55] }

                    TrayBody { id:first; y:40; width:612; host:tray.host; d:tray.d; shown:tray.turn===0; live:tray.open }
                    TrayBody { id:second; y:40; width:612; host:tray.host; d:tray.d; shown:tray.turn===1; live:tray.open }

                    Item {
                        y: 40
                        width: 96
                        height: 96
                        anchors.horizontalCenter: parent.horizontalCenter
                        TrayPart { shown:tray.installing; moving:tray.settled; AppIcon { anchors.fill:parent; app:tray.app } }
                        TrayPart { shown:tray.step==="remove"; moving:tray.settled; SourceIcon { width:96; d:tray.d; source:tray.removed } }
                        TrayPart {
                            shown: tray.step==="notice" || tray.step==="forget"
                            moving: tray.settled
                            Round { width:96; color:tray.calm ? tray.d.focus : tray.d.danger; glyph:tray.calm ? "info" : "alert" }
                        }
                        Rectangle {
                            readonly property bool shown: tray.step==="ready" || tray.step==="instructions"
                            x: 66
                            y: 66
                            width: 46
                            height: 46
                            radius: 23
                            color: tray.d.card
                            antialiasing: true
                            scale: shown ? 1 : 0
                            visible: shown || pop.running
                            GlideScale on scale { id:pop; enabled:tray.settled }
                            Round { anchors.centerIn:parent; width:38; color:tray.d.good; glyph:"check" }
                        }
                    }
                    // They follow the bottom edge. New ones wait in place until the card has grown to show them.
                    Glider {
                        id: seat
                        toY: sheet.full-108
                        still: !tray.settled || buttons.opacity!==1
                        width: parent.width
                        height: 68
                        TrayPart {
                            id: buttons
                            readonly property real half: (width-16)/2
                            shown: !!tray.action
                            moving: tray.settled
                            readonly property rect second: Qt.rect(half+16,0,half,68)
                            TrayPart {
                                shown: tray.asking
                                moving: tray.settled
                                Cta { width:buttons.half; height:68; d:tray.d; focused:false; text:tray.host.t("Annuler") }
                                Cta { visible:tray.host.declining || pill.moving; x:buttons.second.x; width:buttons.half; height:68; d:tray.d; focused:false; still:true; text:tray.action }
                            }
                            // The colour of the focus slides from one button to the other.
                            Shape {
                                id: pill
                                readonly property bool aside: tray.asking && tray.host.declining
                                box: !tray.asking ? Qt.rect(0,0,parent.width,68) : aside ? Qt.rect(0,0,buttons.half,68) : buttons.second
                                radius: 34
                                color: tray.dangerous && !aside ? tray.d.danger : tray.d.focus
                                still: seat.still || tray.d.reduced || tray.d.changing
                                Mask {
                                    whole: pill
                                    Label {
                                        visible: pill.aside || tray.asking && pill.moving
                                        width: buttons.half
                                        height: 68
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        d: tray.d
                                        face: "strong"
                                        color: tray.d.focusInk
                                        text: tray.host.t("Annuler")
                                    }
                                    Glider {
                                        toX: tray.asking ? buttons.second.x+buttons.half/2 : buttons.width/2
                                        toY: 34
                                        still: pill.still
                                        Morph { anchors.centerIn:parent; still:pill.still; d:tray.d; face:"strong"; align:0.5; color:tray.d.focusInk; text:tray.action }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
