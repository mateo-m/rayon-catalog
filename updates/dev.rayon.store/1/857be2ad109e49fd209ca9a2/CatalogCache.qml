import QtQuick 2.15
import "catalog.js" as Catalog

QtObject {
    id:cache
    property var entries:({})
    property var requests:({})
    readonly property int freshFor:5*60*1000
    signal received(string address,var feed,string raw)
    signal failed(string address,string reason)

    function invalidate(url) {
        delete entries[url]
        cancel(url)
    }
    function cancel(url) {
        var job=requests[url]
        if (!job) return
        delete requests[url]
        job.deadline.destroy()
        job.request.abort()
    }
    function read(url) {
        return entries[url] && entries[url].feed
    }
    function seed(url,raw) {
        if(!raw || entries[url])return
        try {entries[url]={feed:Catalog.parseCatalog(raw,url),updated:0}}
        catch(e) {}
    }
    function unavailable(url,reason) {
        var hit=entries[url]
        if (hit) {
            hit.updated=0
            hit.feed=Object.assign({},hit.feed,{offline:true})
        }
        failed(url,reason)
    }
    function refresh(url,force) {
        var hit=entries[url]
        if(requests[url])return
        var age=hit?Date.now()-hit.updated:Infinity
        if(!force && age>=0 && age<freshFor)return
        var req=new XMLHttpRequest()
        var job={request:req,deadline:limit.createObject(cache,{address:url})}
        requests[url]=job
        req.onreadystatechange=function(){
            if(req.readyState!==XMLHttpRequest.DONE || requests[url]!==job)return
            delete requests[url]
            job.deadline.destroy()
            if(req.status!==200)return cache.unavailable(url,"Catalogue inaccessible. Vérifiez l’adresse et votre connexion.")
            var feed
            try {feed=Catalog.parseCatalog(req.responseText,url)}
            catch(e) {return cache.unavailable(url,e.message)}
            entries[url]={feed:feed,updated:Date.now()}
            cache.received(url,feed,req.responseText)
        }
        req.open("GET",force && url===Catalog.officialUrl ? url+"?refresh="+Date.now() : url)
        job.deadline.start()
        req.send()
    }

    property Component limit:Component {
        Timer {
            id:timer
            property string address
            interval:15000
            onTriggered:{
                if (!cache.requests[address] || cache.requests[address].deadline!==timer)return
                cache.cancel(address)
                cache.unavailable(address,"La source ne répond pas. Réessayez plus tard.")
            }
        }
    }
    Component.onDestruction:Object.keys(requests).forEach(function(url){cache.cancel(url)})
}
