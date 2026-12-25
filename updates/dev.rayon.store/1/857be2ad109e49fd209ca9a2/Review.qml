import QtQuick 2.15
import "motion.js" as Motion

// The page of one app. The card chosen in the list grows into its header, and shrinks back when the page closes.
Item {
    id: review
    property var host
    property var browse
    // The enlarged view shows the screenshots meanwhile.
    property bool enlarged: false
    readonly property alias d: look
    Look { id:look; theme:review.host.design; seen:review.visible; turn:6 }
    readonly property bool shown: host.page==="detail"
    readonly property bool lowered: host.screen==="gallery" || host.screen==="preview"
    // Keeps the app drawn while the page leaves.
    property var app: ({})
    readonly property var live: host.current
    onLiveChanged: if (shown) app=live
    readonly property alias action: get
    // The screenshots are in view and nothing moves.
    readonly property bool settled: lowered && !sheet.moving
    // Where the selected screenshot sits on screen, for the enlarged view.
    readonly property rect picture: Qt.rect(54+thumbs.spot,334,480,270)

    // Either the card in the list or the page.
    property bool grown: false
    property bool still: false
    property Item card: null
    property var from: null
    // It stays present until the card is back in the list.
    property bool present: false
    // The page is out of view and shows another app than the one in focus.
    readonly property bool stale: !visible && !!live.file && app!==live
    function fill() {
        app=live
        thumbs.fill()
    }
    // Draws the page once, too faint to see, so that the first one opens as fast as the next ones.
    property bool warming: false
    visible: shown || present || warming
    opacity: warming ? 0.004 : 1
    function warm() {
        if (visible || !live.file) return
        warming=still=true
        app=live
        grown=true
    }
    function cool() {
        if (!warming) return
        grown=warming=false
        still=d.reduced
    }
    function prepare() {
        base.prepare()
        thumbs.frames=4
    }
    onShownChanged: follow()
    onVisibleChanged: follow()
    function follow() {
        if (warming && shown) cool()
        if (!visible || warming || grown===shown) return
        var next=browse && !d.reduced ? browse.card() : null, back=shown && present && next===card
        if (card && card!==next) card.lifted=false
        if (shown) app=live
        card=next
        if (card) card.lifted=true
        // A page that reopens on its way back goes on from there.
        if (!back) {
            still=shown || d.reduced
            from=card ? measure(card) : null
            names.forceLayout()
            base.paint()
            still=d.reduced
        }
        present=true
        grown=shown
        Qt.callLater(rest)
    }
    function rest() {
        if (grown || side.moving) return
        if (card) card.lifted=false
        card=null
        present=false
    }

    function measure(card) {
        function place(item) { return Motion.settled(item,browse) }
        var name=card.caption, spot=place(name), slack=name.horizontalAlignment===Text.AlignHCenter ? (name.width-name.paintedWidth)/2 : 0
        return {
            card: place(card.plate),
            corner: card.badge || card.story ? 36 : 24,
            art: place(card.picture),
            detail: card.picture.detail,
            name: Qt.point(spot.x+slack,spot.y),
            size: name.font.pixelSize,
            badge: card.badge ? place(card.badge) : null,
            story: card.story ? place(card.story) : null
        }
    }
    readonly property string origin: app.url ? app.url.split("/")[2] : ""
    // The end of a host names its owner, so a long one is shortened in the middle.
    readonly property string shortOrigin: origin.length > 44 ? origin.slice(0, 8) + "…" + origin.slice(-35) : origin
    readonly property var facts: !app.file ? [] : [
        {name:host.t("Version"), value:app.version},
        {name:host.t("Taille"), value:host.t("%1 Ko",Math.ceil(app.bytes / 1024))}
    ].concat(app.official || app.local ? [] : [{name:host.t("Source"), value:shortOrigin}])
    readonly property string warning: {
        if (app.offline && !app.local) {
            if (host.simulation) return host.t("Catalogue hors ligne.")
            return host.t("Hors ligne. Seuls les fichiers sur le disque sont disponibles.") +
                   (host.paired ? "" : " " + host.t("Connexion HTTP. Utilisez un réseau de confiance."))
        }
        if (app.url && app.url.indexOf("http://") === 0)
            return host.t("Source non chiffrée. Utilisez un réseau de confiance.")
        if (!host.simulation && !host.paired)
            return host.t("Connexion HTTP. Utilisez un réseau de confiance.")
        return ""
    }

    Glider {
        id: sheet
        toY: review.lowered ? -360 : 0
        still: review.d.reduced
        width: parent.width
        height: 1010

        // Everything but the card enters from the right.
        Glider {
            id: side
            toX: review.grown ? 0 : 240
            onMovingChanged: Qt.callLater(review.rest)
            still: review.still
            width: parent.width
            height: parent.height
            opacity: review.grown ? 1 : 0
            Fade on opacity { enabled:!review.still; rise:[0.33,1]; fall:[0,0.67] }
            Cta {
                id: get
                x: 54
                y: 466
                width: Math.max(330,implicitWidth)
                d: review.d
                focused: host.screen==="confirm" || host.installing || host.screen==="notice"
                text: !host.simulation && review.app.url && !review.app.offline ? host.t("Préparer l’installation") : host.t("Vérifier le fichier")
            }
            Label {
                x: 54
                y: get.y+get.height+16
                width: get.width
                d: review.d
                wrapMode: Text.Wrap
                maximumLineCount: 4
                leading: 1.25
                font.pixelSize: review.d.small-1
                color: review.d.muted
                text: review.warning
            }
            Label {
                x: 440
                y: 466
                width: 420
                d: review.d
                wrapMode: Text.Wrap
                maximumLineCount: 6
                leading: 1.35
                text: review.app.description || ""
            }
            Column {
                x: 910
                y: 470
                width: 316
                spacing: 14
                Repeater {
                    model: review.facts
                    Fact { width:parent.width; d:review.d; ruled:index>0; name:modelData.name; value:modelData.value }
                }
            }
            Thumbs { id:thumbs; x:54; y:694; visible:!review.warming && host.previews.length>0; opacity:review.enlarged ? 0 : 1; host:review.host; d:review.d; still:review.grown && !side.moving }
        }

        Glider {
            id: hero
            readonly property bool away: !review.grown
            readonly property var from: away ? review.from : null
            readonly property color ground: review.d.ground(review.app)
            readonly property bool cut: !!review.app.poster
            readonly property rect frame: cut ? Qt.rect(614,70,600,362) : Qt.rect(1198-336*16/9,68,336*16/9,336)
            // The same picture in the list, which can be cropped a little differently.
            readonly property real ratio: !from ? 1 :
                cut ? Math.min(from.art.width/art.ratio,from.art.height)/Math.min(frame.width/art.ratio,frame.height) :
                      Math.max(from.art.width/frame.width,from.art.height/frame.height)
            toX: review.from || review.grown ? 0 : 240
            still: review.still
            opacity: review.from || review.grown ? 1 : 0
            Fade on opacity { enabled:!review.still; rise:[0.33,1]; fall:[0,0.67] }

            Shape {
                id: base
                box: hero.from ? hero.from.card : Qt.rect(54,40,1172,392)
                radius: hero.from ? hero.from.corner : 36
                color: hero.ground
                still: review.still || review.d.changing
            }
            Label {
                readonly property var was: review.from && review.from.story
                visible: !!was && (hero.away || story.running)
                x: was ? was.x : 0
                y: was ? was.y : 0
                width: was ? was.width : 0
                opacity: hero.away ? 1 : 0
                Fade on opacity { id:story; enabled:!review.still; rise:[0.67,1]; fall:[0,0.33] }
                d: review.d
                wrapMode: Text.Wrap
                maximumLineCount: 4
                leading: 1.3
                color: review.d.soft(hero.ground)
                text: review.app.description || ""
            }
            Glider {
                toX: !hero.from ? hero.frame.x : hero.from.art.x+(hero.from.art.width-width*hero.ratio)/2
                toY: !hero.from ? hero.frame.y : hero.from.art.y+(hero.from.art.height-height*hero.ratio)/(hero.cut ? 1 : 2)
                toScale: hero.ratio
                still: review.still
                width: hero.frame.width
                height: hero.frame.height
                Art {
                    id: art
                    anchors.fill: parent
                    app: review.app
                    d: review.d
                    detail: review.from ? review.from.detail : 960
                    rounded: false
                    reduced: review.d.reduced
                }
                // The list may only have a small copy. The full one replaces it once the card is still.
                Loader {
                    anchors.fill: parent
                    active: review.grown && !side.moving && art.detail<960 && !art.bare
                    sourceComponent: Art { app:review.app; d:review.d; rounded:false; reduced:true; calm:true }
                }
            }
            // The corners take the colour of the card as it leaves the list.
            Repeater {
                model: hero.cut ? 0 : 2
                Trim {
                    visible: !art.bare && (index===0 || !!review.from)
                    box: hero.from ? hero.from.art : hero.frame
                    around: index ? review.d.canvas : hero.ground
                    still: review.still
                    opacity: index===0 || hero.from && hero.from.badge===null ? 1 : 0
                    Fade on opacity { enabled:!review.still; rise:[0.75,1]; fall:[0,0.25] }
                }
            }
            Column {
                id: names
                x: 106
                y: 40+(392-height)/2
                width: 478
                spacing: 12
                Item {
                    visible: !art.bare
                    width: 116
                    height: 116
                    Glider {
                        readonly property var was: hero.from && hero.from.badge
                        toX: was ? was.x-names.x : 0
                        toY: was ? was.y-names.y-parent.y : 0
                        toScale: was ? was.width/116 : 1
                        still: review.still
                        width: 116
                        height: 116
                        opacity: !hero.from || was ? 1 : 0
                        Fade on opacity { enabled:!review.still; rise:[0.4,0.9]; fall:[0.1,0.6] }
                        AppIcon { anchors.fill:parent; app:review.app }
                    }
                }
                Item { visible:!art.bare; width:1; height:2 }
                Item {
                    width: parent.width
                    height: name.height
                    Glider {
                        toX: hero.from ? hero.from.name.x-names.x : 0
                        toY: hero.from ? hero.from.name.y-names.y-parent.y : 0
                        toScale: hero.from ? hero.from.size/name.font.pixelSize : 1
                        still: review.still
                        width: parent.width
                        Title { id:name; width:parent.width; d:review.d; size:68; text:review.app.name || "" }
                    }
                }
            }
        }
    }
}
