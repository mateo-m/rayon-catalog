import QtQuick 2.15
import "catalog.js" as Catalog
import fbx.application 1.0
import "shelf.js" as Shelf
import "search.js" as Search
import "motion.js" as Motion
import "words.js" as Words
import QtQuick.Window 2.15

FocusScope {
    id: store
    property var saved
    property string version
    property string installer: ""
    property int option: 0
    readonly property int languageOption: paired ? 3 : 2
    readonly property int styleOption: languageOption+1
    property alias design: theme
    // The saved appearance applies at once. Only a change made here cross-fades.
    Design { id: theme; reduced:store.reduced || !store.loaded }
    function switchStyle(delta) {
        var next=(veil.chosen+theme.names.length+delta)%theme.names.length
        if (typeof saved.appearance==="string") saved.appearance=theme.names[next]
        if (theme.reduced) theme.index=next
        else veil.take(next)
    }
    // The language picked here, or else the one of the Freebox.
    property string picked: ""
    property string freebox: ""
    readonly property string language: picked || freebox || "fr"
    readonly property var languages: [""].concat(Object.keys(Words.languages))
    function t(text) { return Words.say(language,text,Array.prototype.slice.call(arguments,1)) }
    function switchLanguage(delta) {
        picked=languages[(languages.indexOf(picked)+languages.length+delta)%languages.length]
        if (typeof saved.language==="string") saved.language=picked
        dirty=true
        settle()
    }
    // Tells the movements that wait for it when the next frame is drawn.
    Connections {
        id: beat
        target: store.Window.window
        enabled: false
        function onAfterAnimating() {
            beat.enabled=false
            Motion.drawn()
        }
    }
    Component.onCompleted: Motion.watch=function() {
        if (beat.target) beat.enabled=true
        else Motion.drawn()
    }
    // What is slow to build gets ready while the first screen is in view, one step for each frame.
    property int prepared: 0
    property bool complete: false
    Connections {
        target: store.Window.window
        enabled: store.loaded && !!view.item && !store.complete
        function onFrameSwapped() {
            store.complete=!view.item.prepare(++store.prepared)
            store.Window.window.update()
        }
    }
    Connections {
        target: store.Window.window
        enabled: theme.painted<theme.parts && !veil.visible
        function onFrameSwapped() {
            theme.painted++
            store.Window.window.update()
        }
    }
    // Presses since the engine last cleared its memory, which the start fills too. Left alone, it does that in the middle of a press, which then waits.
    property int presses: 2
    // Once nothing moves, what the next key can open gets its content.
    readonly property bool idle: complete && (presses>1 || veil.wanting || view.item.review.stale || view.item.tray.stale)
    onIdleChanged: if (idle) rest.restart()
    Connections {
        target: store.Window.window
        enabled: store.idle
        function onFrameSwapped() { rest.restart() }
    }
    // Six frames in a row with nothing to draw. Qt has no signal for that.
    Timer {
        id: rest
        interval: 100
        onTriggered: {
            if (view.item.review.stale) view.item.review.fill()
            else if (view.item.tray.stale) view.item.tray.fill()
            else if (veil.wanting) veil.prime()
            else {
                presses=0
                gc()
            }
            if (idle) restart()
        }
    }
    property int previewIndex:0
    readonly property var previews:current.offline || !current.artwork ? [] : current.artwork.screenshots || []
    readonly property bool checkingUpdate: !!updates.pending
    readonly property string updateResult:t(updates.result,updates.newest)
    UpdateCheck {id:updates;version:store.version}
    readonly property bool reduced: saved.motion==="reduced"
    readonly property var contentItem: store
    readonly property bool simulation: gateway.simulation
    readonly property var pad: view.item ? view.item.keyboard : null

    readonly property var featured: ({
        "name": t("Rayon sur GitHub"),
        "url": Catalog.officialUrl,
        "builtIn": true
    })
    readonly property var builtin: Catalog.parseCatalog(Shelf.bundled, Catalog.officialUrl)
    readonly property var addSource: ({
        "name": t("Ajouter une source"),
        "add": true
    })
    property var sources: []
    // What each source calls itself in the language in use.
    property var titles: ({})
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
    // Discover has a large banner and rows of tiles below it. homeIndex counts through all the rows.
    property bool inRow: false
    property int heroIndex: 0
    readonly property var heroes: {
        var all=home.map(function(a,i){return i}).filter(function(i){return !!home[i].file})
        var own=all.filter(function(i){return home[i].official})
        return (own.length ? own : all).slice(0,6)
    }
    readonly property var shelves: {
        var out=[]
        home.forEach(function(a,i) {
            var end=out[out.length-1]
            if (end && (a.add || end.name===a.publisher)) end.count++
            else out.push({name:a.publisher || "", from:i, count:1})
        })
        return out
    }
    readonly property int shelf: {
        for (var i=shelves.length-1;i>0;i--) if (shelves[i].from<=homeIndex) return i
        return 0
    }
    property int sourceIndex: 0
    property int feedIndex: 0
    property bool removing: false
    property string screen: "browse"
    property string notice: ""
    property bool failure: false
    property string previous: "browse"
    readonly property bool installing: ["working","ready","instructions"].indexOf(screen)>=0
    // Trays rise over the page they belong to, so that page stays in view.
    readonly property bool tray: installing || ["notice","remove","forget"].indexOf(screen)>=0 || screen==="disk" && !!status
    readonly property string page: {
        // Reads the screen alone. Another binding may still hold its old value here, and a page change plays a transition.
        var below=screen==="notice" ? previous : screen
        if (["browse","remove","forget"].indexOf(below)>=0 || below==="disk" && !!status) return "browse"
        return below==="keyboard" ? below : below==="loading" || below==="disk" ? "bones" : "detail"
    }
    // Trays that offer a way out next to their action.
    readonly property var choices: ["ready","remove","forget"]
    property bool declining: false
    onScreenChanged: declining=false
    property string fromFeed: "browse"
    property string directory: ""
    property var access: ({
    })
    readonly property var rows: [addSource, featured, {name:t("Fichiers locaux"), local:true, place:t("Freebox Server, dossier Applications TV")}].concat(sources.map(function(row) {
        return Object.assign({},row,{name:titles[row.url] || row.name})
    }))
    readonly property var sections: ["Découvrir", "Sources", "Réglages", "Recherche"]
    readonly property var shelfRows: rows.map(function(row) {
        return row.url ? Object.assign({},row,{apps:home.filter(function(a){return a.source===row.url})}) : row
    })
    readonly property var settingRows: [
        {name:t("Réduire les animations"), on:reduced},
        {name:t("Rechercher des mises à jour"), busy:checkingUpdate}
    ].concat(paired ? [{name:t("Oublier le Server")}] : []).concat([
        {name:t("Langue"), choices:[t("Automatique")].concat(languages.slice(1).map(function(code) { return Words.languages[code] })), choice:languages.indexOf(picked), stepped:true},
        {name:t("Apparence"), choices:theme.names.map(function(name) { return t(name) }), choice:theme.index, stepped:true}
    ])
    readonly property bool removable: tab===1 && !catalog && !!sourceRow.url && !sourceRow.builtIn
    readonly property bool typing: screen==="keyboard"
    readonly property bool fieldActive: searching && !typing && !inTabs && searchIndex<0
    readonly property string pageText: matches.length<=Search.pageSize ? "" :
        t("%1 à %2 sur %3",results.start+1,results.start+results.apps.length,matches.length)
    readonly property bool searching: tab===3 && !catalog
    onSearchingChanged: if (searching) {
        indexed=true
        pad.searching=true
        pad.pos=0
    } else {
        searchIndex=-1
        searchCursor=""
    }
    property string query: ""
    property int caret: 0
    property string searchCursor: ""
    property int searchIndex: -1
    property bool indexed: false
    readonly property var searchData: indexed ? Search.indexApps(home) : []
    readonly property var matches: Search.matches(searchData, query)
    readonly property var results: Search.page(matches, searchCursor)
    readonly property var apps: catalog ? catalog.apps : searching ? results.apps : home
    readonly property int index: catalog ? feedIndex : searching ? searchIndex :
        inRow || !heroes.length ? homeIndex : heroes[Math.min(heroIndex,heroes.length-1)]
    readonly property var current: apps[index] || ({
    })
    readonly property var sourceRow: rows[sourceIndex] || ({
    })
    readonly property bool browsing: screen === "browse"
    readonly property bool paired: !!saved.pairing
    readonly property string status: t(gateway.status)
    readonly property real progress: gateway.progress
    // Cut-outs of what each app shows on screen. Other catalogs use their own cover.
    readonly property var posters: ({"dev.rayon.cadran":"cadran-art.png", "sh.mateo.voir":"voir-art.png"})

    function decorate(raw) {
        var feed=Catalog.localize(raw,language)
        var apps=feed.apps.map(function(a) {
            var art=a.artwork || {}
            return Object.assign({},a,{
                offline:!!feed.offline,
                icon:art.icon || "",
                background:feed.offline?"":art.background || "",
                frost:feed.offline?"":art.frost || "",
                accent:art.accent || "#ff9369",
                official:feed.url===featured.url,
                poster:feed.url===featured.url && posters[a.id] ? Qt.resolvedUrl(posters[a.id]).toString() : "",
                source:feed.url,
                publisher:feed.name
            })
        })
        return Object.assign({},feed,{apps:apps})
    }

    function rebuildHome() {
        function append(raw) {
            var feed=decorate(raw)
            names[feed.url]=feed.name
            feed.apps.forEach(function(a) {
                if (seen[a.sha256] || (feed.url!==featured.url && builtin.apps.some(function(b){return b.id===a.id})))
                    return;

                entries.push(a);
                seen[a.sha256] = true;
            });
        }

        var entries = [];
        var names = {
        };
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
        titles=names
        var selection=searching && searchIndex>=0 ? current.sha256 : ""
        var old=home[homeIndex]
        home = entries.concat([addSource]);
        if (selection) {
            var hit=matches.findIndex(function(row){return row.app.sha256===selection})
            searchCursor=hit<0 ? "" : matches[hit].key
            searchIndex=hit<0 ? -1 : hit-results.start
        }
        var position=old?home.findIndex(function(a){return a.id===old.id && a.source===old.source}):-1
        homeIndex=position>=0?position:Math.min(homeIndex,home.length-1)
        heroIndex=Math.max(0,Math.min(heroIndex,heroes.length-1))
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
        if (languages.indexOf(saved.language)>0) picked=saved.language
        freebox=Words.fromServer(gateway.language) || saved.freebox || ""
        if (typeof saved.appearance==="string") theme.index=Math.max(0,theme.names.indexOf(saved.appearance))
        rebuildHome();
        for (var i = 0; i < home.length; i++) if (home[i].sha256 === saved.lastFile) {
            homeIndex = i;
            inRow = heroes.indexOf(i)<0;
            heroIndex = Math.max(0,heroes.indexOf(i));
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
    // The lists update once the page or the card has left, because rebuilding them would hold up its exit.
    readonly property bool covered: !!view.item && (view.item.review.visible || view.item.tray.visible)
    onBrowsingChanged: settle()
    onCoveredChanged: settle()
    onTabChanged: if (dirty) rebuildHome()
    function settle() {
        if (!loaded || !browsing || covered) return
        var spoken=Words.fromServer(gateway.language)
        if (spoken && spoken!==freebox) {
            freebox=spoken
            dirty=true
        }
        if (freebox && typeof saved.freebox==="string") saved.freebox=freebox
        if (dirty) applyCatalogs()
    }
    function save(list) {
        saved.feeds = JSON.stringify(list);
        sources = list;
        dirty = true;
        settle();
    }

    function show(text, backTo, calm) {
        notice = t(text);
        failure = !calm;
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
        openCatalog({name:t("Fichiers locaux"),local:true,apps:files})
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
            } else if (searching && !inTabs && searchIndex>=0) {
                keyboard()
            } else if (searching && !inTabs && query) {
                search("")
            } else if (tab !== 0 || inTabs) {
                inTabs = false;
                tab = 0;
            } else {
                Qt.quit();
            }
        } else if (screen==="keyboard" && searching) {
            if (query) search("")
            else {
                screen="browse"
                tab=0
            }
        } else if (screen==="disk") {
            gateway.cancel()
            screen="browse"
        } else if (screen === "loading") {
            cache.cancel(loadingUrl)
            screen = fromFeed;
        } else if (screen === "working") {
            gateway.cancel();
            if (simulation) screen="confirm"
            else show("Le téléchargement peut continuer dans Mes Téléchargements.", "confirm", true);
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
        // Set on entry, so the letters keep their layout while they leave.
        pad.searching = searching;
        if (!searching) {
            pad.value = "";
            pad.pos = 0;
        }
        searchIndex=-1
        pad.upper = false;
        screen = "keyboard";
        pad.forceActiveFocus();
    }

    function search(text) {
        searchIndex=-1
        searchCursor=""
        query=text.slice(0,64)
        caret=query.length
    }
    function type(text) {
        if (query.length>=64) return
        var at=caret
        search(query.slice(0,at)+text+query.slice(at))
        caret=at+1
    }
    function erase() {
        var at=caret
        if (!at) return
        search(query.slice(0,at-1)+query.slice(at))
        caret=at-1
    }

    function leaveLetters(dx,dy) {
        if (dx && !apps.length) return
        screen="browse"
        searchIndex=dx ? 0 : -1
        keys.forceActiveFocus()
    }

    function moveSearch(dx,dy) {
        if (searchIndex<0) {
            if (dy<0) inTabs=true
            else if (dy>0) keyboard()
            else caret=Math.max(0,Math.min(query.length,caret+dx))
            return
        }
        if (dx<0 && searchIndex%Search.columns===0) return keyboard()
        var next=searchIndex+dx+dy*Search.columns
        if (next<0) {
            if (results.previous) {
                searchCursor=results.previous
                searchIndex=apps.length+next
            } else {
                searchIndex=-1
                inTabs=true
            }
        } else if (next<apps.length) {
            searchIndex=next
        } else if (results.next) {
            searchCursor=results.next
            searchIndex=Math.min(next-Search.pageSize,apps.length-1)
        } else if (dy>0 && Math.floor(searchIndex/Search.columns)<Math.floor((apps.length-1)/Search.columns)) {
            searchIndex=apps.length-1
        }
    }

    function moveHome(dx,dy) {
        if (!inRow && heroes.length) {
            if (dy<0) inTabs=true
            else if (dy>0) {
                inRow=true
                if (shelf>0) homeIndex=0
            } else heroIndex=Math.max(0,Math.min(heroes.length-1,heroIndex+dx))
            return
        }
        var row=shelves[shelf]
        if (dx) homeIndex=Math.max(row.from,Math.min(row.from+row.count-1,homeIndex+dx))
        else if (dy<0 && !shelf) {
            if (heroes.length) inRow=false
            else inTabs=true
        } else if (shelves[shelf+dy]) {
            var next=shelves[shelf+dy]
            homeIndex=next.from+Math.min(homeIndex-row.from,next.count-1)
        }
    }

    function moveCatalog(dx,dy) {
        if (dy<0 && feedIndex<5) return back()
        var next=feedIndex+dx+dy*5
        if (next>=apps.length && dy>0 && Math.floor(feedIndex/5)===Math.floor((apps.length-1)/5)) return
        feedIndex=Math.max(0,Math.min(apps.length-1,next))
    }

    function openItem() {
        if(screen==="gallery") {
            screen="preview"
            return
        }
        if (declining || screen === "preview" || screen === "notice" || screen === "instructions") {
            back();
            return;
        }
        if (!loaded)
            return;
        // A quick press can come before the last page has left. It must open the newest version.
        if (dirty && browsing) applyCatalogs();

        if (screen === "forget") {
            saved.pairing = "";
            gateway.session = "";
            show("Ce Player a oublié le Server. Vous pouvez retirer l’accès de Rayon dans Freebox OS.", "browse", true);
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
            if (simulation) return
            try {
                App.urlOpen("file://" + path, "application/vnd.freebox.qmlpack");
            } catch (e) {
                show(t("Ouvrez le fichier depuis Disques → Mes disques → %1", directory.slice(1).replace("/", " → ") + " → " + installer), "browse", true);
            }
        } else if (browsing) {
            if (inTabs) {
                move(0,1)
                return;
            }
            if (catalog || tab === 0 || searching) {
                if (current.add || (searching && searchIndex<0))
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
            } else if (option===languageOption) {
                switchLanguage(1)
            } else if (option===styleOption) {
                switchStyle(1)
            } else if (paired) {
                screen = "forget";
            } else {
                back();
            }
        }
    }

    function move(dx, dy) {
        if (choices.indexOf(screen)>=0) {
            if (dx) declining=dx<0
            return
        }
        if (screen==="confirm") {
            if (dy>0 && previews.length) screen="gallery"
            return
        }
        if (screen==="gallery" && dy<0) return back()
        if ((screen==="gallery" || screen==="preview") && previews.length>1) {
            previewIndex=Math.max(0,Math.min(previews.length-1,previewIndex+(screen==="preview" ? dx+dy : dx)))
            return
        }
        if (!browsing || !loaded) return

        if (inTabs) {
            if (dy>0) {
                inTabs=false
                inRow=false
                if (searching) keyboard()
            } else tab=Math.max(0,Math.min(sections.length-1,tab+dx))
        } else if (catalog) {
            moveCatalog(dx,dy)
        } else if (searching) {
            moveSearch(dx,dy)
        } else if (tab===0) {
            moveHome(dx,dy)
        } else if (tab===1) {
            if (dy<0 && !removing && sourceIndex===0) {
                inTabs=true
                return
            }
            removing=dx>0 && removable
            sourceIndex=Math.max(0,Math.min(rows.length-1,sourceIndex+dy))
        } else {
            if (dx && option===styleOption) switchStyle(dx)
            else if (dx && option===languageOption) switchLanguage(dx)
            else if (dy<0 && option===0) inTabs=true
            else option=Math.max(0,Math.min(styleOption,option+dy))
        }
    }

    Server {
        id: gateway

        settings: saved
        onLanguageChanged: store.settle()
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
            presses++
            event.accepted = true;
            if (store.browsing && store.searching && (event.key===Qt.Key_Backspace || Search.isText(event.text))) {
                store.inTabs=false
                if (event.key===Qt.Key_Backspace) store.erase()
                else store.type(event.text)
                return
            }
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
            case Qt.Key_PageDown:
            case Qt.Key_PageUp:
                if (store.browsing && store.searching && !store.inTabs) {
                    var cursor=event.key===Qt.Key_PageDown ? store.results.next : store.results.previous
                    if (cursor) {
                        store.searchCursor=cursor
                        store.searchIndex=Math.max(0,Math.min(store.searchIndex,store.apps.length-1))
                    }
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

        Item {
            id: stage
            anchors.fill: parent
            Rectangle {
                anchors.fill: parent
                color: theme.canvas
            }

            Loader {
                id: view
                anchors.centerIn: parent
                width:1280; height:720
                active: theme.ready
                onLoaded: store.restore()
                scale: Math.min(keys.width / 1280, keys.height / 720)
                sourceComponent: Item {
                    property alias keyboard: keyboardPanel
                    property alias review: review
                    property alias tray: tray
                    // Returns false once everything is ready.
                    function prepare(step) {
                        if (step===1) keyboardPanel.ready=true
                        else if (step===2) review.warm()
                        // The frame after next has drawn it for sure.
                        else if (step===4) review.cool()
                        else if (step===5) store.indexed=true
                        else if (step===6) review.prepare()
                        else if (step===7) tray.prepare()
                        else if (step===8) large.frames=4
                        else if (step>8) return browser.prepare()
                        return true
                    }

                    Panel {
                        width: parent.width
                        height: parent.height
                        shown: store.page==="browse" || store.page==="bones" || store.page==="keyboard" && store.searching
                        side: -1
                        d: theme
                        Browse { id:browser; anchors.fill:parent; host:store; travelling:review.shown }
                    }
                    Panel {
                        id: letters
                        width: parent.width
                        height: parent.height
                        shown: store.page==="keyboard" || store.page==="browse" && store.searching
                        side: store.page==="detail" || !!store.catalog ? -1 : 1
                        d: theme
                        turn: 5
                        Keyboard {
                            id: keyboardPanel
                            host: store
                            d: letters.look
                            anchors.fill: parent
                            onClose: store.back()
                            onLeave: store.leaveLetters(dx,dy)
                            onSubmit: store.fetchSource(address)
                        }
                    }
                    Review { id:review; anchors.fill:parent; host:store; browse:browser; enlarged:large.visible }
                    Tray {
                        id: tray
                        anchors.fill: parent
                        host: store
                        source: store.page==="detail" ? review.action : store.removing ? browser.remover : null
                    }
                    Previews { id:large; anchors.fill:parent; host:store; from:review.picture; ready:review.settled }
                }
            }
        }
        Veil {
            id: veil
            anchors.fill: parent
            scene: stage
            theme: store.design
            armed: store.browsing && store.tab===2 && !store.inTabs && store.option===store.styleOption && !theme.reduced && !store.checkingUpdate
        }
    }
}
