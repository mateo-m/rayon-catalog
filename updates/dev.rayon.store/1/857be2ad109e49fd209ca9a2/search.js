var columns = 3
var pageSize = columns * 3

function fold(text) {
    return text.toLowerCase().replace(/œ/g,"oe").replace(/æ/g,"ae")
        .normalize("NFD").replace(/[\u0300-\u036f]/g,"").replace(/[-'’\s]+/g," ").trim()
}

function indexApps(apps) {
    return apps.filter(function(app) { return !!app.file }).map(function(app) {
        var name = fold(app.name)
        return {app:app, key:name+"\u0000"+app.sha256,
                text:name+" "+fold(app.description)+" "+fold(app.publisher)}
    }).sort(function(a,b) { return a.key < b.key ? -1 : a.key > b.key ? 1 : 0 })
}

function matches(index, query) {
    var terms = fold(query)
    if (!terms) return index
    var words = terms.split(" ")
    return index.filter(function(row) {
        return words.every(function(word) { return row.text.indexOf(word) >= 0 })
    })
}

// A cursor is a name and package hash. A refresh can insert or remove apps before it.
function page(rows, cursor) {
    var low = 0, high = rows.length
    while (low < high) {
        var mid = (low + high) >> 1
        if (rows[mid].key < cursor) low = mid + 1
        else high = mid
    }
    var start = Math.floor(Math.min(low, Math.max(0, rows.length-1)) / pageSize) * pageSize
    return {
        apps: rows.slice(start, start+pageSize).map(function(row) { return row.app }),
        start: start,
        previous: start ? rows[start-pageSize].key : "",
        next: start+pageSize < rows.length ? rows[start+pageSize].key : ""
    }
}

function isText(text) {
    return /^[a-zA-Z0-9À-ÖØ-öø-ÿŒœ '’._-]$/.test(text)
}
