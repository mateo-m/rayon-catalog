import QtQuick 2.15

Item {
    id: page
    property var host
    readonly property var d: host.design
    // A list of apps lies to the right of the sections. Its skeleton holds the place until it arrives.
    readonly property bool bones: host.page==="bones"
    readonly property bool opened: !!host.catalog || bones
    readonly property bool front: !opened
    // Keeps showing the skeleton or the list while the panel leaves.
    property bool waiting: false
    onBonesChanged: if (bones || host.catalog) waiting=bones
    readonly property alias remover: remove
    // The chosen card is on its way to or from the app page, so nothing marks its place.
    property bool travelling: false
    // These keep their content while their panel leaves.
    property var feed: ({apps:[]})
    property var found: []
    property string counted: ""
    Connections {
        target: page.host
        function onCatalogChanged() {
            if (!page.host.catalog) return
            page.feed=page.host.catalog
            page.waiting=page.bones
        }
        function onResultsChanged() { page.read() }
        function onPageTextChanged() { page.read() }
        function onSearchingChanged() { page.read() }
    }
    // The results wait behind the other sections. What is in view stays as it is while it leaves.
    function read() {
        if (!host.searching && finder.visible) return
        if (found!==host.results.apps) found=host.results.apps
        counted=host.pageText
    }
    // Builds one more tile for the lists that are still empty. Returns false once they have enough.
    function prepare() { return picks.prepare(6) || grid.prepare(20) }
    // Discover moves up by whole rows.
    readonly property int scroll: -(host.inRow ? host.shelf : 0)*244
    function side(index) { return opened || index<host.tab ? -1 : 1 }
    // The card that opens the app page.
    function card() {
        if (opened) return grid.tile()
        if (host.searching) return finds.tile()
        var part=host.inRow ? rows.itemAt(host.shelf) : banners.itemAt(host.heroIndex)
        return !part || !part.item ? null : host.inRow ? part.item.tile() : part.item
    }

    // Discover: featured apps, then one row per source.
    Panel {
        id: discover
        readonly property bool shelved: page.host.inRow && !page.host.inTabs
        width: parent.width
        height: parent.height
        shown: page.front && page.host.tab===0
        side: page.side(0)
        d: page.d
        turn: 1
        Glider {
            toY: page.scroll
            still: discover.look.reduced
            width: parent.width
            height: parent.height
            Glider {
                toX: 54-page.host.heroIndex*1196
                toY: 96
                still: discover.look.reduced
                Repeater {
                    id: banners
                    model: page.host.heroes.length
                    Loader {
                        x: index*1196
                        active: Math.abs(index-page.host.heroIndex)<2
                        sourceComponent: Banner {
                            d: discover.look
                            app: page.host.home[page.host.heroes[index]] || ({})
                        }
                    }
                }
            }
            Repeater {
                id: rows
                model: page.host.shelves.length
                Loader {
                    readonly property var info: page.host.shelves[index] || ({from:0,count:0,name:""})
                    y: 480+index*244
                    active: Math.abs(index-page.host.shelf)<3
                    sourceComponent: Shelf {
                        d: discover.look
                        title: info.name
                        items: page.host.home.slice(info.from,info.from+info.count)
                        active: discover.shelved && index===page.host.shelf
                        column: page.host.homeIndex-info.from
                    }
                }
            }
            Ring {
                readonly property Item row: rows.count>page.host.shelf && rows.itemAt(page.host.shelf) ? rows.itemAt(page.host.shelf).item : null
                d: discover.look
                shown: !page.host.inTabs && page.host.tab===0
                away: page.travelling
                picture: discover.shelved && row ? Qt.rect(row.spot-4.3,480+page.host.shelf*244+47.6,222.6,126.8) : Qt.rect(54,96,1172,360)
                corner: discover.shelved ? 25 : 36
            }
        }
    }

    Panel {
        id: origins
        width: parent.width
        height: parent.height
        shown: page.front && page.host.tab===1
        side: page.side(1)
        d: page.d
        turn: 2
        Item {
            x: 44
            y: 106
            width: 432
            height: 566
            clip: true
            Glider {
                id: list
                property int first: 0
                readonly property int at: page.host.sourceIndex
                onAtChanged: first=Math.max(0,Math.min(page.host.rows.length-7,Math.max(at-5,Math.min(at-1,first))))
                toX: 10
                toY: 10-first*78
                still: origins.look.reduced
                Marker {
                    d: origins.look
                    shown: page.host.tab===1 && !page.host.inTabs
                    target: Qt.rect(0,list.at*78,412,72)
                    radius: 24
                    color: page.host.removing ? origins.look.fill : origins.look.tint
                }
                Repeater {
                    // A count, so the other lines stay when one is added or removed.
                    model: page.host.rows.length
                    Line { y:index*78; width:412; d:origins.look; source:page.host.rows[index] || ({}); title:source.name || "" }
                }
                // Above the lines, so that it passes over their words.
                Marker {
                    d: origins.look
                    shown: page.host.tab===1 && !page.host.inTabs && !page.host.removing
                    target: Qt.rect(0,list.at*78,412,72)
                    radius: 24
                    line: 5
                    edge: origins.look.ring
                }
            }
        }
        Swap {
            width: parent.width
            height: parent.height
            d: origins.look
            position: page.host.sourceIndex
            Label {
                x: 534
                y: 130
                width: 692
                d: origins.look
                color: origins.look.muted
                elide: Text.ElideMiddle
                text: page.host.sourceRow.place || page.host.sourceRow.url || ""
            }
            Tiles {
                id: picks
                x: 534
                y: 160
                height: 384
                d: origins.look
                columns: 3
                items: ((page.host.shelfRows[page.host.sourceIndex] || {}).apps || []).slice(0,6)
            }
            SourceIcon { visible:!!page.host.sourceRow.add || !!page.host.sourceRow.local; x:806; y:270; width:150; d:origins.look; source:page.host.sourceRow }
            Cta { id:remove; x:534; y:584; d:origins.look; danger:true; visible:page.host.removable; focused:page.host.removing; text:page.host.t("Retirer") }
        }
    }

    Panel {
        id: options
        width: parent.width
        height: parent.height
        shown: page.front && page.host.tab===2
        side: page.side(2)
        d: page.d
        turn: 1
        Marker {
            d: options.look
            shown: page.host.tab===2 && !page.host.inTabs
            target: Qt.rect(230,148+page.host.option*78,820,72)
            radius: 24
            color: options.look.tint
        }
        Column {
            x: 230
            y: 148
            spacing: 6
            Repeater {
                model: page.host.settingRows.length
                Line {
                    readonly property var row: page.host.settingRows[index] || ({})
                    width: 820
                    d: options.look
                    title: row.name || ""
                    value: row.choices ? row.choices[row.choice] : ""
                    toggle: "on" in row
                    on: !!row.on
                    ruled: index<page.host.settingRows.length-1 && (page.host.inTabs || page.host.option!==index && page.host.option!==index+1)
                    stepped: !!row.stepped
                    busy: !!row.busy
                }
            }
        }
        Marker {
            d: options.look
            shown: page.host.tab===2 && !page.host.inTabs
            target: Qt.rect(230,148+page.host.option*78,820,72)
            radius: 24
            line: 5
            edge: options.look.ring
        }
        Label {
            x: 254
            y: 164+page.host.settingRows.length*78
            width: 772
            d: options.look
            color: options.look.muted
            wrapMode: Text.Wrap
            text: page.host.option===1 ? page.host.updateResult : ""
            opacity: text ? 1 : 0
            Soft on opacity {}
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 652
            d: options.look
            color: options.look.muted
            font.pixelSize: options.look.small
            text: "Rayon "+page.host.version
        }
    }

    // Search: the field and the letters stay on the left, see Keyboard.qml.
    Panel {
        id: finder
        width: parent.width
        height: parent.height
        shown: page.host.searching
        onVisibleChanged: if (!visible) page.read()
        side: page.side(3)
        d: page.d
        turn: 3
        Swap {
            width: parent.width
            height: parent.height
            d: finder.look
            position: page.host.results.start
            Tiles {
                id: finds
                x: 534
                y: 160
                height: 560
                d: finder.look
                columns: 3
                items: page.found
                chosen: page.host.searching && !page.host.inTabs ? page.host.searchIndex : -1
                travelling: page.travelling
            }
        }
        Label {
            x: 534
            y: 330
            width: 692
            horizontalAlignment: Text.AlignHCenter
            d: finder.look
            face: "display"
            font.pixelSize: 36
            text: page.host.t("Aucun résultat")
            opacity: page.found.length ? 0 : 1
            visible: !page.found.length || none.running
            Soft on opacity { id:none; enabled:!finder.look.reduced }
        }
        Morph {
            anchors.right: parent.right
            anchors.rightMargin: 54
            y: 118
            d: finder.look
            align: 1
            color: finder.look.muted
            size: finder.look.small
            text: page.counted
        }
    }

    // One bar for every section, so it stays in place while they change.
    Glider {
        toY: 22+(page.host.tab===0 ? page.scroll : 0)
        still: page.d.reduced
        width: parent.width
        opacity: page.front ? 1 : 0
        visible: page.front || bar.running
        Soft on opacity { id:bar }
        Tabs { anchors.horizontalCenter:parent.horizontalCenter; host:page.host }
    }

    Panel {
        id: stack
        width: parent.width
        height: parent.height
        shown: page.opened
        d: page.d
        turn: 4
        Item {
            width: parent.width
            height: parent.height
            opacity: page.waiting ? 0 : 1
            visible: !page.waiting || ready.running
            Soft on opacity { id:ready; enabled:stack.visible }
            // Leaves with the first row, so the grid can use the full height.
            Glider {
                toY: -grid.above*184
                still: stack.look.reduced
                width: parent.width
                Label {
                    x: 54
                    y: 34
                    width: 700
                    height: 60
                    verticalAlignment: Text.AlignVCenter
                    d: stack.look
                    face: "display"
                    font.pixelSize: 44
                    text: page.feed.name || ""
                }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 54
                    y: 48
                    spacing: 30
                    Label {
                        d: stack.look
                        face: "strong"
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !!page.feed.offline && !page.feed.local
                        text: page.host.t("Hors ligne")
                    }
                    Hint { visible:!!page.feed.url; d:stack.look; button:page.host.t("Menu"); action:page.host.t("Actualiser") }
                }
            }
            Tiles {
                id: grid
                x: 54
                y: 108
                height: 612
                d: stack.look
                items: page.feed.apps
                chosen: page.host.catalog ? page.host.feedIndex : -1
                travelling: page.travelling
            }
            Column {
                visible: !page.feed.apps.length
                anchors.horizontalCenter: parent.horizontalCenter
                y: 280
                width: 800
                spacing: 18
                Label { d:stack.look; face:"display"; width:parent.width; horizontalAlignment:Text.AlignHCenter; font.pixelSize:44; text:page.host.t(page.feed.local ? "Aucun fichier" : "Catalogue vide") }
                Label { d:stack.look; color:stack.look.muted; width:parent.width; horizontalAlignment:Text.AlignHCenter; wrapMode:Text.Wrap; leading:1.35; text:page.feed.local ? page.host.t("Seuls les fichiers de vos sources dans Applications TV apparaissent ici.") : "" }
            }
        }
        Item {
            opacity: page.waiting ? 1 : 0
            visible: page.waiting || wait.running
            Soft on opacity { id:wait; enabled:stack.visible }
            // One pulse for all the shapes.
            Skeleton {
                tint: "transparent"
                reduced: stack.look.reduced
                Rectangle { x:54; y:42; width:300; height:44; radius:16; color:stack.look.fill; antialiasing:true }
                Repeater {
                    model: page.waiting || wait.running ? 15 : 0
                    Item {
                        x: 54+index%5*240
                        y: 124+Math.floor(index/5)*184
                        Rectangle { width:214; height:122; radius:24; color:stack.look.fill; antialiasing:true }
                        Rectangle { x:42; y:138; width:130; height:20; radius:10; color:stack.look.fill; antialiasing:true }
                    }
                }
            }
        }
    }
}
