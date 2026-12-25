import QtQuick 2.15

Item {
    id:check
    property string version
    property var pending:null
    property string result:""
    property string newest:""
    readonly property string failure:"Vérification impossible. Réessayez plus tard."

    function message(info) {
        if (!info || info.id!=="dev.rayon.store" || info.api!==1 ||
            typeof info.version!=="string" || !/^\d{1,5}\.\d{1,5}\.\d{1,5}$/.test(info.version) ||
            typeof info.revision!=="string" || !/^[a-f0-9]{24}$/.test(info.revision))return failure
        var local=version.split("."),next=info.version.split(".")
        for(var i=0;i<3;i++){
            if(+next[i]>+local[i]){
                newest=info.version
                return "Rayon %1 est disponible. Quittez et rouvrez Rayon pour la charger."
            }
            if(+next[i]<+local[i])break
        }
        return "Rayon est à jour."
    }

    function start(){
        if(pending)return
        result=""
        var req=new XMLHttpRequest()
        pending=req
        req.onreadystatechange=function(){
            if(req.readyState!==XMLHttpRequest.DONE || pending!==req)return
            deadline.stop()
            pending=null
            if(req.status!==200 || req.responseText.length>1024){result=failure;return}
            try {result=message(JSON.parse(req.responseText))}
            catch(e){result=failure}
        }
        req.open("GET","https://mateo-m.github.io/rayon-catalog/updates/dev.rayon.store/1/current.json?check="+Date.now())
        deadline.start()
        req.send()
    }
    Timer {
        id:deadline
        interval:9000
        onTriggered:{
            var req=check.pending
            check.pending=null
            if(req)req.abort()
            check.result=check.failure
        }
    }
}
