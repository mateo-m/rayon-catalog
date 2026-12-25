var officialUrl = "https://mateo-m.github.io/rayon-catalog/apps.json"

function fail(text) { throw new Error(text) }

function label(value, limit) {
    if (typeof value !== "string" || !value.trim() || value.length > limit ||
        /[\u0000-\u001f\u007f-\u009f\u202a-\u202e\u2066-\u2069<>]/.test(value)) fail("Le texte de la source est invalide.")
    return value.trim()
}

function sourceUrl(value) {
    var url = value.trim()
    if (url.indexOf("://") === -1) url = (/^\d+\./.test(url) ? "http://" : "https://") + url
    var lan = /^http:\/\/((?:192\.168|10\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01]))\.\d{1,3}\.\d{1,3})(?::([1-9]\d{0,4}))?(\/[a-zA-Z0-9_./~-]*)?$/.exec(url)
    if (lan) {
        if (lan[1].split(".").some(function(n){return Number(n)>255 || String(Number(n))!==n}) ||
            (lan[2] && Number(lan[2])>65535) || /\/\.\.?($|\/)/.test(url)) fail("Adresse locale invalide.")
        if (!lan[3]) url += "/"
        if (url.slice(-1)==="/") url += "rayon.json"
        if (url.length>256) fail("Adresse trop longue.")
        return url
    }
    var match = /^https:\/\/([a-z0-9.-]+)(\/[a-zA-Z0-9_./~-]*)?$/.exec(url)
    if (!match || url.length > 256 || !/^(?:[a-z0-9][a-z0-9-]{0,62}\.)+[a-z]{2,63}$/.test(match[1]) ||
        /\.(local|lan|internal|localhost|home|invalid)$/.test(match[1]) || /\/\.\.?($|\/)/.test(url))
        fail("Saisissez une adresse HTTPS sans mot de passe ni paramètres.")
    if (!match[2]) url += "/"
    if (url.slice(-1)==="/") url += "rayon.json"
    if (url.length>256) fail("Adresse trop longue.")
    return url
}

function presentation(style, base) {
    if (style === undefined) return {}
    if (!style || typeof style !== "object" || Array.isArray(style))
        fail("Vérifiez les illustrations du catalogue.")
    var result={}
    function asset(name) {
        if (typeof name!=="string" || !/^[a-zA-Z0-9][a-zA-Z0-9_-]{0,79}\.(png|jpe?g)$/.test(name))
            fail("Utilisez une image PNG ou JPEG du catalogue.")
        return base+name
    }
    ;["icon", "background", "frost"].forEach(function(key) {
        if (style[key]!==undefined) result[key]=asset(style[key])
    })
    if (typeof style.iconPng==="string" && style.iconPng.length<=24576 &&
        style.iconPng.length%4===0 && /^iVBORw0KGgo[A-Za-z0-9+/]+={0,2}$/.test(style.iconPng))
        result.iconData="data:image/png;base64,"+style.iconPng
    if(style.screenshots!==undefined) {
        if(!Array.isArray(style.screenshots) || style.screenshots.length>8)
            fail("Utilisez huit captures d’écran au maximum.")
        result.screenshots=style.screenshots.map(asset)
    }
    if (style.accent!==undefined) {
        if (typeof style.accent!=="string" || !/^#[a-fA-F0-9]{6}$/.test(style.accent))
            fail("Vérifiez la couleur de l’application.")
        result.accent=style.accent
    }
    return result
}

// The catalog's own text shows in every language it leaves out.
function translations(languages, base) {
    function object(value) {
        if (!value || typeof value !== "object" || Array.isArray(value)) fail("Vérifiez les traductions du catalogue.")
        return value
    }
    var result = {}
    if (languages === undefined) return result
    Object.keys(object(languages)).forEach(function(code) {
        if (!/^[a-z]{2}$/.test(code)) fail("Vérifiez les traductions du catalogue.")
        var words = object(languages[code]), apps = {}
        Object.keys(object(words.apps || {})).forEach(function(id) {
            var app = object(words.apps[id])
            apps[id] = {}
            if (app.description !== undefined) apps[id].description = label(app.description,160)
            if (app.screenshots !== undefined) apps[id].screenshots = presentation({screenshots:app.screenshots},base).screenshots
        })
        result[code] = {apps:apps}
        if (words.name !== undefined) result[code].name = label(words.name,34)
    })
    return result
}

function localize(feed, language) {
    var words = feed.translations && feed.translations[language]
    if (!words) return feed
    return Object.assign({},feed,{name:words.name || feed.name, apps:feed.apps.map(function(app) {
        var own = words.apps[app.id]
        if (!own) return app
        return Object.assign({},app,{
            description: own.description || app.description,
            artwork: own.screenshots ? Object.assign({},app.artwork,{screenshots:own.screenshots}) : app.artwork
        })
    })})
}

function parseCatalog(raw, url) {
    if (typeof raw !== "string" || raw.length > 131072) fail("Cette source est trop volumineuse.")
    var data
    try { data = JSON.parse(raw) } catch (e) { fail("Cette adresse ne renvoie pas un catalogue Rayon.") }
    if (!data || data.schema !== 1 || !Array.isArray(data.apps) || data.apps.length > 100)
        fail("Format incompatible. Utilisez un catalogue Rayon version 1.")
    var ids = [], files = []
    var base=url.slice(0,url.lastIndexOf("/")+1)
    var apps = data.apps.map(function(row) {
        if (!row || typeof row.id !== "string" || row.id.length > 100 || !/^[a-z][a-z0-9-]*(\.[a-z][a-z0-9-]*)+$/.test(row.id) ||
            row.id === "dev.rayon.store" || (row.id === "sh.mateo.voir" && url !== officialUrl) || row.id.indexOf("fr.freebox.") === 0 ||
            ids.indexOf(row.id) >= 0) fail("Identifiant réservé ou en double.")
        if (typeof row.version !== "string" || !/^\d{1,5}\.\d{1,5}\.\d{1,5}$/.test(row.version) ||
            typeof row.file !== "string" || !/^[a-zA-Z0-9][a-zA-Z0-9_-]{0,50}-\d+\.\d+\.\d+\.fbxqml$/.test(row.file) ||
            !row.file.endsWith("-" + row.version + ".fbxqml") || files.indexOf(row.file.toLowerCase()) >= 0)
            fail("Vérifiez les versions et les noms des fichiers .fbxqml.")
        if (!Number.isInteger(row.bytes) || row.bytes <= 0 || row.bytes > 8388608 ||
            typeof row.sha256 !== "string" || !/^[a-f0-9]{64}$/.test(row.sha256))
            fail("La taille ou l’empreinte du fichier est invalide.")
        ids.push(row.id)
        files.push(row.file.toLowerCase())
        return {id:row.id, name:label(row.name,34), description:label(row.description,160),
            version:row.version, file:row.file, bytes:row.bytes, sha256:row.sha256,
            artwork:presentation(row.artwork,base), url:base+row.file}
    })
    return {name:label(data.name,34),url:url,apps:apps,translations:translations(data.translations,base)}
}

// Limit the space used by catalog snapshots without evicting a saved address.
function remember(history, url, raw) {
    var updated = {}
    if (raw.length <= 49152) updated[url] = raw
    Object.keys(history).forEach(function(key) {
        if (key!==url && typeof history[key]==="string") {
            updated[key]=history[key]
            if (JSON.stringify(updated).length>65536) delete updated[key]
        }
    })
    return JSON.stringify(updated).length<=65536 ? updated : {}
}
