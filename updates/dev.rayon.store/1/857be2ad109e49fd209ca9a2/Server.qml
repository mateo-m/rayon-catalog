import QtQuick 2.15
import "digest.js" as Crypto

Item {
    id: server
    readonly property bool simulation: false

    property var settings
    property string endpoint: "http://mafreebox.freebox.fr/api/v8/"
    property string session: ""
    property string storage: ""
    property var pending: null
    property var later: null
    property var selected: null
    readonly property string installer: selected ? selected.file.slice(0,-7)+"-"+selected.sha256.slice(0,12)+".fbxqml" : ""
    property int generation: 0
    property real progress: -1
    property string status: ""
    readonly property bool busy: watchdog.running
    // The language of the Freebox, as it names it.
    property string language: ""
    signal failed(string message)
    signal listed(var entries)
    signal verified(string directory, string name, var capabilities)

    function cancel() {
        generation++
        watchdog.stop()
        poll.stop()
        slices.cancel()
        later = null
        var old = pending
        pending = null
        selected = null
        progress = -1
        status = ""
        if (old) old.abort()
    }

    function stop(message) {
        cancel()
        failed(message)
    }

    function request(path, body, done, binary) {
        var req = new XMLHttpRequest()
        var id = generation
        pending = req
        req.onreadystatechange = function() {
            if (id !== generation || req !== pending || req.readyState !== XMLHttpRequest.DONE) return
            pending = null
            if (req.status !== 200) {
                stop("Le Freebox Server ne répond pas. Vérifiez la connexion.")
                return
            }
            try {
                if (binary) {
                    done(req.response)
                    return
                }
                var reply = JSON.parse(req.responseText)
                if (!reply.success) {
                    if (reply.error_code === "invalid_token" || reply.error_code === "auth_required") {
                        session = ""
                        stop("La session a expiré. Réessayez ou reconnectez le Server.")
                    } else if (reply.error_code === "insufficient_rights" || reply.error_code === "denied") {
                        stop("Dans Freebox OS, autorisez Rayon à gérer les fichiers et les téléchargements.")
                    } else if (reply.error_code === "path_not_found") {
                        stop("Fichier introuvable dans Applications TV.")
                    } else stop("Le Server a refusé la demande. Vérifiez les autorisations de Rayon.")
                    return
                }
                done(reply.result)
            } catch (e) {
                stop("Réponse du Server illisible. Réessayez.")
            }
        }
        req.open(body === null ? "GET" : "POST", endpoint + path)
        if (session && path.indexOf("login/") !== 0) req.setRequestHeader("X-Fbx-App-Auth",session)
        if (binary) req.responseType = "arraybuffer"
        if (body === null) req.send()
        else {
            var form = typeof body === "string"
            req.setRequestHeader("Content-Type",form ? "application/x-www-form-urlencoded" : "application/json")
            req.send(form ? body : JSON.stringify(body))
        }
    }

    // Some versions may only answer once Rayon has a session. Without an answer, nothing changes.
    function askLanguage() {
        var req = new XMLHttpRequest()
        req.onreadystatechange = function() {
            if (req.readyState !== XMLHttpRequest.DONE || req.status !== 200) return
            try {
                var reply = JSON.parse(req.responseText)
                if (reply.success && /^[a-z]{3}$/.test(reply.result.lang)) language = reply.result.lang
            } catch (e) {}
        }
        req.open("GET", endpoint + "lang/")
        if (session) req.setRequestHeader("X-Fbx-App-Auth",session)
        req.send()
    }
    onSessionChanged: if (session && !language) askLanguage()
    Component.onCompleted: askLanguage()

    function pair() {
        status = "Validez Rayon sur l’écran du Freebox Server."
        request("login/authorize/",{app_id:"dev.rayon.store",app_name:"Rayon",app_version:"0.3.1",device_name:"Freebox Player"},function(ticket) {
            if (!ticket || !Number.isInteger(ticket.track_id) || !ticket.app_token) return stop("Impossible d’associer le Server.")
            function check() {
                request("login/authorize/"+ticket.track_id,null,function(state) {
                    if (state.status === "pending") return repeat(check)
                    if (state.status !== "granted") return stop("Demande refusée ou expirée. Réessayez.")
                    settings.pairing = ticket.app_token
                    login()
                })
            }
            check()
        })
    }

    function login() {
        status = ""
        request("login/",null,function(info) {
            var password = Crypto.Digest.answer(settings.pairing,info.challenge)
            request("login/session/",{app_id:"dev.rayon.store",app_version:"0.3.1",password:password},function(reply) {
                if (!reply.session_token) return stop("La connexion a échoué. Reconnectez le Server.")
                session = reply.session_token
                openDisk()
            })
        })
    }

    // The API gives a task ID but does not notify this QML client when the task changes.
    function repeat(fn) {
        later = fn
        poll.restart()
    }

    function prepare(app) {
        if (busy) return
        selected = app
        watchdog.restart()
        if (!settings.pairing) pair()
        else if (!session) login()
        else openDisk()
    }

    function openDisk() {
        request("system/",null,function(info) {
            var drive = info.user_main_storage
            if (!drive || /[\/\\]/.test(drive)) return stop("Le disque du Server est indisponible.")
            storage = "/"+drive+"/Applications TV"
            request("fs/ls/"+Qt.btoa("/"+drive),null,function(folder) {
                if (Array.isArray(folder)) folder={entries:folder}
                if (!folder || !Array.isArray(folder.entries)) return stop("Impossible de lire le disque.")
                var found=folder.entries.filter(function(f){return f.name==="Applications TV"})[0]
                if (!found) {
                    if (!selected && !folder.cursor) {cancel();listed([]);return}
                    if(folder.cursor) return stop("Créez le dossier Applications TV sur le disque.")
                    return request("fs/mkdir/",{parent:Qt.btoa("/"+drive),dirname:"Applications TV"},download)
                }
                if (found.link || found.type!=="dir") return stop("Le dossier Applications TV est indisponible.")
                download()
            })
        })
    }

    function download() {
        var dest = Qt.btoa(storage)
        request("fs/ls/"+dest,null,function(folder) {
            if (Array.isArray(folder)) folder={entries:folder}
            if (!selected) {
                if (folder.cursor) return stop("Trop de fichiers dans Applications TV.")
                if (!Array.isArray(folder.entries)) return stop("Impossible de lire le disque.")
                cancel()
                listed(folder.entries)
                return
            }
            if (folder.entries.some(function(f){return f.name.toLowerCase()===installer.toLowerCase()}))
                return inspect(storage+"/"+installer)
            if (folder.entries.some(function(f){return f.name.toLowerCase()===selected.file.toLowerCase()}))
                return inspect(storage+"/"+selected.file)
            if (folder.cursor) return stop("Trop de fichiers dans Applications TV.")
            if (selected.offline)
                return stop("Ce fichier manque sur le disque. Rouvrez la source quand elle sera en ligne.")
            request("downloads/stats/",null,function(stats) {
                if (stats.conn_ready===false)
                    return stop("Le gestionnaire de téléchargements du Server est hors ligne. Vérifiez sa connexion et celle de son VPN dans Freebox OS. Les fichiers sur le disque restent disponibles.")
                startDownload()
            })
        })
    }

    function startDownload() {
        var form = "download_url="+encodeURIComponent(selected.url)+"&download_dir="+encodeURIComponent(Qt.btoa(storage+"/"))
        request("downloads/add",form,function(result) {
            var id = result.id
            if (!Number.isInteger(id)) return stop("Le Server n’a pas accepté le téléchargement.")
            function check() {
                request("downloads/"+id,null,function(task) {
                    if (task.id !== id) return stop("Impossible d’identifier le téléchargement.")
                    progress = task.size>0 && task.rx_bytes>=0 ? Math.min(1,task.rx_bytes/task.size) : -1
                    if (task.status==="done") {
                        request("downloads/"+id+"/files",null,function(files) {
                            if (!Array.isArray(files) || files.length!==1 || String(files[0].task_id)!==String(id) ||
                                files[0].name!==selected.file || Qt.atob(files[0].filepath).replace(/\/+/g,"/")!==storage+"/"+selected.file)
                                return stop("Le fichier reçu ne correspond pas au catalogue.")
                            inspect(storage+"/"+selected.file)
                        })
                    } else if (["starting","queued","downloading","checking","retry"].indexOf(task.status)>=0) repeat(check)
                    else stop("Le téléchargement s’est arrêté. Consultez Mes Téléchargements.")
                })
            }
            check()
        })
    }

    // FreeStore can accept a download without adding its tile. Hand off a separate, verified file.
    function stage(key) {
        progress = -1
        var target = storage+"/"+installer
        request("fs/cat/",{files:[key], dst:Qt.btoa(target), multi_volumes:false,
            delete_files:false, append:false, overwrite:false},function(task) {
            var id=task.id
            if (!Number.isInteger(id) || task.type!=="cat") return stop("Copie refusée par le Server.")
            function check() {
                request("fs/tasks/"+id,null,function(result) {
                    if (result.id!==id || result.type!=="cat") return stop("Copie inconnue.")
                    if (result.state==="done" && result.error==="none") inspect(target)
                    else if (result.state==="running" || result.state==="queued") repeat(check)
                    else stop("Copie interrompue. Vérifiez l’espace libre sur le Server.")
                })
            }
            check()
        })
    }

    function inspect(path) {
        progress = -1
        var key = Qt.btoa(path)
        request("fs/info/"+key,null,function(file) {
            if (!file || file.link || file.type!=="file" || file.path!==key || file.size!==selected.bytes ||
                file.mimetype!=="application/vnd.freebox.qmlpack") return stop("Fichier différent ou incomplet. Installation bloquée.")
            request("dl/"+key,null,function(data) {
                var different="Le fichier ne correspond pas à son empreinte. Installation bloquée."
                if (!data || data.byteLength!==selected.bytes) return stop(different)
                slices.run(Crypto.Digest.hashing(data),function(hash) {
                    if (hash!==selected.sha256) return stop(different)
                    slices.run(Crypto.Digest.reading(data),function(manifest) {
                        if (manifest.identifier!==selected.id || manifest.name!==selected.name || manifest.version!==selected.version)
                            return stop("Le nom, la version ou l’identifiant diffère du catalogue. Installation bloquée.")
                        if (path===storage+"/"+selected.file) return stage(key)
                        var name = installer
                        cancel()
                        verified(storage,name,manifest.capabilities || {})
                    },function() { stop("Impossible de lire ce paquet. Installation bloquée.") })
                },function() { stop(different) })
            },true)
        })
    }

    Slices { id:slices }
    Timer {
        id: poll
        interval: 1000
        onTriggered: if (server.later) server.later()
    }
    Timer {
        id: watchdog
        interval: 120000
        onTriggered: server.stop("Délai dépassé. Vérifiez le Server avant de réessayer.")
    }
}
