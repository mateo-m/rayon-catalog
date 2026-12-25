.pragma library

// Every movement follows one spring: a 0.24 s response that settles without a bounce.
// It runs as a curve on Qt's drawing thread, so a busy main thread never holds a frame back.
var duration=400
var stiffness=10.64

function clamp(t) { return Math.max(0,Math.min(1,t)) }

// The spring at the moment s, from 0 to 1, when it starts with the speed push.
function place(push,s) { return 1-(1+(stiffness-push)*s)*Math.exp(-stiffness*s) }
function speed(push,s) { return (push+stiffness*(stiffness-push)*s)*Math.exp(-stiffness*s) }
function when(done) {
    var a=0, b=1, i, m
    for (i=0;i<16;i++) {
        m=(a+b)/2
        if (place(0,m)<done) a=m
        else b=m
    }
    return a
}

// Cubic pieces through the knots, in the form that Easing.Bezier reads.
function spline(knots,value,slope) {
    var out=[], i, p, q, h, m
    for (i=1;i<knots.length;i++) {
        p=knots[i-1]
        q=knots[i]
        h=(q-p)/3
        m=(p+q)/2
        out.push(p+h,value(p)+h*slope(p,m),q-h,value(q)-h*slope(q,m),q,value(q))
    }
    out[out.length-2]=1
    out[out.length-1]=1
    return out
}
var straight=[]
var made={}
function curve(push) {
    var start=Math.round(push*2)/2, end=place(start,1)
    if (!made[start]) made[start]=spline([0,0.08,0.2,0.36,0.6,1],
        function(s) { return place(start,s)/end },function(s) { return speed(start,s)/end })
    return made[start]
}
// A fade that starts and ends while the spring passes from a to b.
function fade(a,b) {
    var key=a+">"+b, end=place(0,1), from=a>0 ? when(a) : 0, to=b<1 ? when(b) : 1
    if (!made[key]) made[key]=spline((from ? [0] : []).concat([from,from+(to-from)*0.2,from+(to-from)*0.5,to],to<1 ? [1] : []),
        function(s) { return clamp((place(0,s)/end-a)/(b-a)) },
        function(s,middle) { return middle>from && middle<to ? speed(0,s)/end/(b-a) : 0 })
    return made[key]
}

// A slow device can take several key presses before it draws one frame. Movements begin with that frame,
// and an animator that is replaced before it has no place of its own yet. So each leg knows its first frame.
var watch=null
var frame=null
function next() {
    var start=frame || {at:0}
    if (!frame) {
        frame=start
        if (watch) watch()
        else drawn()
    }
    return start
}
function drawn() {
    if (frame) frame.at=Date.now()
    frame=null
}
// How much of a leg is done, from 0 to 1.
function done(leg,time,now) {
    return leg.start.at ? clamp(((now || Date.now())-leg.start.at)/time) : 0
}
// How far a fade from a to b is at the moment s.
function faded(a,b,s) { return clamp((place(0,s)/place(0,1)-a)/(b-a)) }

// The colour in view at the moment t of a change from a to b.
function mixed(a,b,t) {
    a=Qt.lighter(a,1)
    b=Qt.lighter(b,1)
    return Qt.rgba(a.r+(b.r-a.r)*t,a.g+(b.g-a.g)*t,a.b+(b.b-a.b)*t,a.a+(b.a-a.a)*t)
}

// One leg of a movement. A new one starts where the last one is now, with its speed.
// Legs that stay together share the moment "now", because the gap between two readings can be worth three pixels.
function rest(value) { return {from:value,to:value,push:0,start:{at:1}} }
function aim(leg,to,now) {
    var s=done(leg,duration,now), span=leg.to-leg.from, moving=s<1
    var from=moving ? leg.from+span*place(leg.push,s) : leg.to
    var push=moving && to!==from ? span*speed(leg.push,s)/(to-from) : 0
    return {from:from,to:to,push:Math.max(0,Math.min(stiffness,push)),start:next()}
}

// Where an item will stand in the given ancestor once everything is still.
function settled(item,root) {
    var box={x:0,y:0,width:item.width,height:item.height}, s, x, y, middle
    for (;item && item!==root;item=item.parent) {
        s=item.toScale===undefined ? item.scale : item.toScale
        x=item.toX===undefined ? item.x : item.toX
        y=item.toY===undefined ? item.y : item.toY
        // Items here scale around their top left corner (0) or their centre.
        middle=item.transformOrigin===0 ? 0 : (1-s)/2
        box={
            x: x+item.width*middle+box.x*s,
            y: y+item.height*middle+box.y*s,
            width: box.width*s,
            height: box.height*s
        }
    }
    return Qt.rect(box.x,box.y,box.width,box.height)
}

// Pairs the letters two labels share, in order. The others fade beside their neighbour.
function letters(before,after,width,align) {
    function places(text) {
        var start=-width(text)*align
        return text.split("").map(function(_,i) { return start+width(text.slice(0,i)) })
    }
    var was=places(before), now=places(after), common=[], i, j
    for (i=before.length;i>=0;i--) {
        common[i]=[]
        for (j=after.length;j>=0;j--)
            common[i][j]=i===before.length || j===after.length ? 0 :
                before[i]===after[j] ? common[i+1][j+1]+1 : Math.max(common[i+1][j],common[i][j+1])
    }
    var out=[], drift=0
    i=0
    j=0
    while (i<before.length || j<after.length) {
        if (i<before.length && j<after.length && before[i]===after[j]) {
            drift=now[j]-was[i]
            out.push({text:after[j],from:was[i],to:now[j],kind:0})
            i++
            j++
        } else if (i<before.length && (j===after.length || common[i+1][j]>=common[i][j+1])) {
            out.push({text:before[i],from:was[i],to:was[i]+drift,kind:-1})
            i++
        } else {
            out.push({text:after[j],from:now[j]-drift,to:now[j],kind:1})
            j++
        }
    }
    // Neighbours that move and fade alike travel as one piece, because each piece costs time to start.
    return out.reduce(function(parts,letter) {
        var last=parts[parts.length-1]
        if (last && last.kind===letter.kind && Math.abs(last.to-last.from-letter.to+letter.from)<0.5) last.text+=letter.text
        else parts.push(letter)
        return parts
    },[]).filter(function(part) { return part.text!==" " })
}
