import QtQuick 2.15
import QtQuick.Window 2.15

// A grid of apps. When its list changes, the apps that stay move to their new place.
// Qt's own grid can lose or misplace a tile when its list changes during a move, so this one places them itself.
Item {
    id: tiles
    property var d
    property var items: []
    property int columns: 5
    property int chosen: -1
    property bool travelling: false
    property var known: ({})
    property var keys: []
    property bool flowing: false
    property int above: 0
    readonly property int rows: Math.ceil(height/184)
    // Rows ready below the ones in view. Each frame after a new list adds one, so the list itself appears sooner.
    property int ahead: 0
    width: columns*240

    function tile() {
        for (var i=0;i<entries.count;i++)
            if (entries.get(i).place===chosen && !entries.get(i).gone) return grid.itemAt(i)
        return null
    }
    function follow() {
        if (chosen<0) return
        var row=Math.floor(chosen/columns), fits=Math.max(1,Math.floor((height-6)/184))
        above=Math.max(row-fits+1,Math.min(row,above))
    }
    function sync() {
        var seen={}, next={}, stays=false, i
        keys=items.map(function(app) {
            var key=(app.sha256 || "")+"#"+(app.publisher || "")
            seen[key]=(seen[key] || 0)+1
            if (seen[key]>1) key+="#"+seen[key]
            next[key]=app
            return key
        })
        for (i=0;i<entries.count;i++) if (next[entries.get(i).key] && !entries.get(i).gone) stays=true
        flowing=stays && visible && !d.reduced
        known=next
        if (!stays) above=ahead=0
        follow()
        place(true)
        flowing=true
    }
    // A tile without a place waits for the next app, because building one is slow.
    function prepare(count) {
        if (entries.count>=count) return false
        entries.append({key:"",place:-1,gone:true})
        return true
    }
    function park(i) { entries.set(i,{key:"",place:-1,gone:true}) }
    // Keeps the rows in view and four more, for what is still on its way out and what comes next.
    function place(changed) {
        var top=Math.max(0,above-2), first=top*columns, end=Math.min(keys.length,Math.min(top+rows+4,above+rows+ahead)*columns)
        var spots={}, missing=[], free=[], fresh=[], moving=flowing, i, entry, spot
        for (i=first;i<end;i++) spots[keys[i]]=i
        for (i=entries.count-1;i>=0;i--) {
            entry=entries.get(i)
            spot=spots[entry.key]
            if (entry.place<0) free.push(i)
            else if (spot!==undefined) {
                delete spots[entry.key]
                if (entry.place!==spot) entries.setProperty(i,"place",spot)
                if (entry.gone) entries.setProperty(i,"gone",false)
            } else if (known[entry.key] || !moving) free.push(i)
            else if (!entry.gone) entries.setProperty(i,"gone",true)
        }
        for (i=first;i<end;i++) if (spots[keys[i]]===i) missing.push(i)
        flowing=false
        missing.forEach(function(spot) {
            var enters=changed && moving
            // A row that leaves becomes the one that arrives, which is faster than a new one.
            var next={key:keys[spot],place:spot,gone:enters}, at=free.length ? free.pop() : entries.count
            entries.set(at,next)
            if (enters) fresh.push(at)
        })
        free.forEach(function(i) { if (entries.get(i).place>=0) park(i) })
        flowing=moving
        fresh.forEach(function(i) { entries.setProperty(i,"gone",false) })
    }
    function sweep() {
        flowing=false
        for (var i=0;i<entries.count;i++) if (entries.get(i).place>=0 && entries.get(i).gone && !grid.itemAt(i).fading) park(i)
        flowing=true
    }
    onItemsChanged: sync()
    onChosenChanged: {
        var was=above
        follow()
        if (above!==was) place(false)
    }
    Component.onCompleted: sync()

    Connections {
        target: tiles.Window.window
        enabled: tiles.visible && tiles.ahead<4
        function onFrameSwapped() {
            tiles.ahead++
            tiles.place(false)
            tiles.Window.window.update()
        }
    }
    ListModel { id:entries }
    Glider {
        width: parent.width
        height: parent.height
        toY: 16-tiles.above*184
        still: tiles.d.reduced || !tiles.flowing
        Repeater {
            id: grid
            model: entries
            Tile {
                id: tile
                readonly property var live: tiles.known[model.key]
                readonly property real toX: model.place%tiles.columns*240
                readonly property real toY: Math.floor(model.place/tiles.columns)*184
                readonly property bool gone: model.gone
                visible: model.place>=0 && !lifted
                readonly property alias fading: fade.running
                onLiveChanged: if (live) item=live
                onFadingChanged: if (!fading && gone) Qt.callLater(tiles.sweep)
                d: tiles.d
                chosen: !gone && tiles.chosen===model.place
                z: gone ? -1 : chosen ? 1 : 0
                opacity: gone ? 0 : 1
                Travel { item: tile; toX: tile.toX; toY: tile.toY; still: !tiles.flowing || tiles.d.reduced }
                Soft on opacity { id: fade; enabled: tiles.flowing && !tiles.d.reduced }
            }
        }
        Ring {
            z: 2
            d: tiles.d
            shown: tiles.chosen>=0 && tiles.chosen<tiles.keys.length
            away: tiles.travelling
            // Matches the size of the tile in focus.
            picture: Qt.rect(tiles.chosen%tiles.columns*240-4.3,Math.floor(tiles.chosen/tiles.columns)*184-2.4,222.6,126.8)
        }
    }
}
