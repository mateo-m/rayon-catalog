import QtQuick 2.15
import "catalog.js" as Catalog
import fbx.application 1.0
import "shelf.js" as Shelf

FocusScope {
    id: store
    property var saved
    property string version
    property string installer: ""
    property int option: 0
    property int previewIndex:0
    readonly property var previews:current.offline || !current.artwork ? [] : current.artwork.screenshots || []
    readonly property string updateResult:updates.result
    UpdateCheck {id:updates;version:store.version}
    readonly property bool reduced: saved.motion==="reduced"
    readonly property var contentItem: store
    Component.onCompleted:restore()

    readonly property var featured: ({
        "name": "Rayon sur GitHub",
        "url": Catalog.officialUrl,
        "builtIn": true
    })
    readonly property var builtin: Catalog.parseCatalog(Shelf.bundled, featured.url)
    readonly property var addSource: ({
        "name": "Ajouter une source",
        "add": true
    })
    property var sources: []
    property var snapshots: ({
    })
    property var catalog: null
    property var home: []
    property string loadingUrl: ""
    property bool dirty: false
    property bool loaded: false
    property int tab: 0
    property bool inTabs: false
    property int homeIndex: 0
    property int sourceIndex: 0
    property int feedIndex: 0
    property bool removing: false
    property string screen: "browse"
    property string notice: ""
    property string previous: "browse"
    property string fromFeed: "browse"
    property string directory: ""
    property var access: ({
    })
    readonly property var rows: [addSource, featured, {name:"Fichiers locaux", local:true}].concat(sources)
    readonly property var apps: catalog ? catalog.apps : home
    readonly property int index: catalog ? feedIndex : homeIndex
    readonly property var current: apps[index] || ({
    })
    readonly property var sourceRow: rows[sourceIndex] || ({
    })
    readonly property bool browsing: screen === "browse"
    readonly property bool paired: !!saved.pairing
    readonly property string status: gateway.status
    readonly property real progress: gateway.progress
    readonly property color muted: "#b9bed3"
    readonly property color accent: "#ff9369"

    function decorate(feed) {
        var apps=feed.apps.map(function(a) {
            var art=a.artwork || {}
            return Object.assign({},a,{
                offline:!!feed.offline,
                icon:feed.offline?"":art.icon || "",
                background:feed.offline?"":art.background || "",
                frost:feed.offline?"":art.frost || "",
                accent:art.accent || "#ff9369",
                publisher:feed.name
            })
        })
        return Object.assign({},feed,{apps:apps})
    }

    function rebuildHome() {
        function append(feed) {
            decorate(feed).apps.forEach(function(a) {
                if (seen[a.sha256] || (feed.url!==featured.url && builtin.apps.some(function(b){return b.id===a.id})))
                    return;

                entries.push(a);
                seen[a.sha256] = true;
            });
        }

        var entries = [];
        var seen = {
        };
        var feeds = [featured].concat(sources);
        feeds.forEach(function(source) {
            cache.seed(source.url,snapshots[source.url] || (source.builtIn ? Shelf.bundled : ""))
            var feed=cache.read(source.url)
            if (source.builtIn && !feed)
                feed=builtin
            if(feed)append(feed)
        })
        dirty=false
        var old=home[homeIndex]
        home = entries.concat([addSource]);
        var position=old?home.findIndex(function(a){return a.id===old.id && a.publisher===old.publisher}):-1
        homeIndex=position>=0?position:Math.min(homeIndex,home.length-1)
    }

    function restore() {
        if (loaded)
            return;

        try {
            var list = JSON.parse(saved.feeds || "[]");
            if (Array.isArray(list))
                sources = list.slice(0, 20).filter(function(f) {
                try {
                    return f.url !== featured.url && Catalog.sourceUrl(f.url) === f.url && Catalog.label(f.name, 34) === f.name;
                } catch (e) {
                    return false;
                }
            });

        } catch (e) {
            sources = [];
        }
        try {
            var data = JSON.parse(saved.catalogs || "{}");
            if (data && typeof data === "object" && !Array.isArray(data))
                snapshots = data;

        } catch (e) {
            snapshots = {
            };
        }
        rebuildHome();
        for (var i = 0; i < home.length; i++) if (home[i].sha256 === saved.lastFile) {
            homeIndex = i;
        }
        loaded = true;
        screen = "browse";
        keys.forceActiveFocus();
        cache.refresh(featured.url,false)
    }

    function applyCatalogs() {
        if (!browsing && screen!=="loading") {
            dirty=true
            return
        }
        rebuildHome()
        var updated=catalog && catalog.url && cache.read(catalog.url)
        if (!updated) return
        var selected=current.id
        catalog=decorate(updated)
        feedIndex=Math.max(0,updated.apps.findIndex(function(a){return a.id===selected}))
    }

    // Keep the exact package under review until the user returns to the list.
    onBrowsingChanged:if (browsing && dirty) applyCatalogs()
    function save(list) {
        saved.feeds = JSON.stringify(list);
        sources = list;
        rebuildHome();
    }

    function show(text, backTo) {
        notice = text;
        previous = backTo || "browse";
        screen = "notice";
        keys.forceActiveFocus();
    }

    function openCatalog(feed) {
        feedIndex = 0;
        catalog = decorate(feed);
        screen = "browse";
        inTabs = false;
        removing = false;
    }

    function openDisk() {
        if (gateway.busy) return
        catalog=null
        screen="disk"
        gateway.prepare(null)
    }

    function listFiles(entries) {
        var files=home.filter(function(a){
            return a.file && entries.some(function(f){
                return f.name===a.file && !f.link && f.type==="file" && f.size===a.bytes
            })
        }).map(function(a){return Object.assign({},a,{offline:true,local:true})})
        openCatalog({name:"Fichiers locaux",local:true,apps:files})
    }

    Connections {
        target: Qt.application
        function onStateChanged(){
            if(Qt.application.state===Qt.ApplicationActive && store.browsing && store.catalog && store.catalog.local)
                store.openDisk()
        }
    }

    function useSnapshot(message) {
        var url = loadingUrl;
        var feed=cache.read(url) || (url===featured.url ? builtin : null)
        if (feed) {
            openCatalog(Object.assign({},feed,{offline:true}))
            return
        }
        show(message, fromFeed);
    }

    function fetchSource(input) {
        var url;
        fromFeed = screen;
        try {
            url = Catalog.sourceUrl(input);
        } catch (e) {
            show(e.message, fromFeed);
            return;
        }
        if (url !== featured.url && sources.length >= 20 && !sources.some(function(s) {
            return s.url === url;
        })) {
            show("Vous avez déjà 20 sources. Retirez-en une pour continuer.", fromFeed);
            return;
        }
        loadingUrl=url
        keys.forceActiveFocus()
        var hit=cache.read(url)
        if(hit)present(hit)
        else screen="loading"
        cache.refresh(url,false)
    }

    function present(feed) {
        tab=1
        sourceIndex=rows.findIndex(function(row){return row.url===feed.url})
        openCatalog(feed)
    }

    CatalogCache {
        id:cache
        onReceived:{
            if (store.snapshots[address]!==raw) {
                store.snapshots=Catalog.remember(store.snapshots,address,raw)
                store.saved.catalogs=JSON.stringify(store.snapshots)
            }
            var next=store.sources.slice()
            if (address!==store.featured.url) {
                var at=next.findIndex(function(s){return s.url===address})
                next[at<0 ? next.length : at]={name:feed.name,url:address}
                store.saved.feeds=JSON.stringify(next)
                store.sources=next
            }
            store.applyCatalogs()
            if (store.screen==="loading" && store.loadingUrl===address) store.present(feed)
        }
        onFailed:{
            if(cache.read(address))store.applyCatalogs()
            if(store.screen==="loading" && store.loadingUrl===address)store.useSnapshot(reason)
        }
    }

    function back() {
        if (!loaded) {
            Qt.quit();
            return;
        }
        if(screen==="preview" || screen==="gallery") {
            screen=screen==="preview"?"gallery":"confirm"
            return
        }
        if (screen === "browse") {
            if (catalog) {
                catalog = null;
            } else if (removing) {
                removing = false;
            } else if (tab !== 0 || inTabs) {
                inTabs = false;
                tab = 0;
            } else {
                Qt.quit();
            }
        } else if (screen==="disk") {
            gateway.cancel()
            screen="browse"
        } else if (screen === "loading") {
            cache.cancel(loadingUrl)
            screen = fromFeed;
        } else if (screen === "working") {
            gateway.cancel();
            show("Le téléchargement peut continuer dans Mes Téléchargements.", "confirm");
        } else if (catalog && catalog.local) {
            openDisk()
        } else if (screen === "notice") {
            screen = previous;
        } else {
            screen = "browse";
        }
        if (screen === "keyboard")
            pad.forceActiveFocus();
        else
            keys.forceActiveFocus();
    }

    function keyboard() {
        pad.value = "";
        pad.upper = false;
        pad.pos = 0;
        screen = "keyboard";
        pad.forceActiveFocus();
    }

    function openItem() {
        if(screen==="gallery") {
            screen="preview"
            return
        }
        if (screen === "preview" || screen === "notice" || screen === "instructions") {
            back();
            return;
        }
        if (!loaded)
            return;

        if (screen === "forget") {
            saved.pairing = "";
            gateway.session = "";
            show("Ce Player a oublié le Server. Vous pouvez retirer l’accès de Rayon dans Freebox OS.");
        } else if (screen === "remove") {
            var url = sourceRow.url;
            cache.invalidate(url)
            delete snapshots[url]
            saved.catalogs = JSON.stringify(snapshots);
            save(sources.filter(function(s) {
                return s.url !== url;
            }));
            sourceIndex = Math.min(sourceIndex, rows.length - 1);
            removing = false;
            screen = "browse";
        } else if (screen === "confirm") {
            screen = "working";
            gateway.prepare(current);
        } else if (screen === "ready") {
            var path = (directory + "/" + installer).split("/").map(encodeURIComponent).join("/");
            saved.lastFile = current.sha256;
            screen = "instructions";
            try {
                App.urlOpen("file://" + path, "application/vnd.freebox.qmlpack");
            } catch (e) {
                show("Ouvrez le fichier depuis Disques → Mes disques → " + directory.slice(1).replace("/", " → ") + " → " + installer);
            }
        } else if (browsing) {
            if (inTabs) {
                inTabs = false;
                return;
            }
            if (catalog || tab === 0) {
                if (current.add)
                    keyboard();
                else if (current.file) {
                    previewIndex=0
                    screen = "confirm";
                }
                else
                    back();
            } else if (tab === 1) {
                if (sourceRow.add)
                    keyboard();
                else if (sourceRow.local)
                    openDisk()
                else if (removing)
                    screen = "remove";
                else
                    fetchSource(sourceRow.url);
            } else if (option===0) {
                saved.motion=reduced?"full":"reduced"
            } else if (option===1) {
                updates.start()
            } else if (paired) {
                screen = "forget";
            } else {
                back();
            }
        }
    }

    function move(dx, dy) {
        if(screen==="confirm" && dy>0 && previews.length) {
            screen="gallery"
            return
        }
        if(screen==="gallery" && dy<0) return back()
        if((screen==="gallery" || screen==="preview") && dx && previews.length>1) {
            previewIndex=Math.max(0,Math.min(previews.length-1,previewIndex+dx))
            return
        }
        if (!browsing || !loaded)
            return;

        if (inTabs) {
            if (dy > 0)
                inTabs = false;

            tab = Math.max(0, Math.min(2, tab + dx));
        } else if (catalog) {
            if (dy < 0)
                back();
            else
                feedIndex = Math.max(0, Math.min(apps.length - 1, feedIndex + dx));
        } else if (dy < 0 && (tab===0 || (tab===1 && sourceIndex===0) || (tab===2 && option===0))) {
            inTabs = true;
        } else if (tab===2) {
            option=Math.max(0,Math.min(paired?2:1,option+dy))
        } else if (tab === 0) {
            homeIndex = Math.max(0, Math.min(home.length - 1, homeIndex + dx));
        } else if (tab === 1) {
            removing = dx > 0 && !!sourceRow.url && !sourceRow.builtIn;
            sourceIndex = Math.max(0, Math.min(rows.length - 1, sourceIndex + dy));
        }
    }

    Server {
        id: gateway

        settings: saved
        onListed: store.listFiles(entries)
        onFailed: {
            if(store.catalog && store.catalog.local) store.catalog=null
            store.show(message,store.screen==="disk" || !store.catalog && store.tab===1 ? "browse" : "confirm")
        }
        onVerified: {
            store.directory = directory;
            store.installer = name;
            store.access = capabilities;
            store.screen = "ready";
        }
    }

    Item {
        id: keys

        anchors.fill: parent
        focus: true
        Keys.onPressed: {
            event.accepted = true;
            switch (event.key) {
            case Qt.Key_Escape:
            case Qt.Key_Back:
                if (!event.isAutoRepeat)
                    store.back();

                break;
            case Qt.Key_Menu:
                if(store.browsing && store.catalog && store.catalog.url && !event.isAutoRepeat) {
                    store.loadingUrl=store.catalog.url
                    cache.refresh(store.catalog.url,true)
                } else if (store.loaded && store.browsing && !store.catalog) {
                    store.inTabs = true;
                    store.removing = false;
                }
                break;
            case Qt.Key_Up:
                store.move(0, -1);
                break;
            case Qt.Key_Down:
                store.move(0, 1);
                break;
            case Qt.Key_Right:
                store.move(1, 0);
                break;
            case Qt.Key_Left:
                store.move(-1, 0);
                break;
            case Qt.Key_Return:
            case Qt.Key_Select:
            case Qt.Key_Enter:
                if (!event.isAutoRepeat)
                    store.openItem();

                break;
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#0b0d18"
        }

        Item {
            width: 1280
            height: 720
            anchors.centerIn: parent
            scale: Math.min(parent.width / 1280, parent.height / 720)

            Backdrop {anchors.fill:parent;host:store}
            Panel {
                width:parent.width;height:parent.height
                shown:store.browsing
                reduced:store.reduced
                offset:-20
                Browse {anchors.fill:parent;host:store}
            }
            Panel {
                width:parent.width;height:parent.height
                shown:!store.browsing && store.screen!=="keyboard"
                reduced:store.reduced
                Review {anchors.fill:parent;host:store}
            }
            Panel {
                width:parent.width;height:parent.height
                shown:store.screen==="keyboard"
                reduced:store.reduced
                Keyboard {
                    id:pad
                    reduced:store.reduced
                    anchors.fill:parent
                    onClose:store.back()
                    onSubmit:store.fetchSource(address)
                }
            }
        }
    }
}
