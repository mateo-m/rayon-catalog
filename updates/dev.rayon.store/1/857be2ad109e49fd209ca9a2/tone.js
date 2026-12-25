function linear(v) { return v<=0.03928 ? v/12.92 : Math.pow((v+0.055)/1.055,2.4) }
function luminance(c) { return 0.2126*linear(c.r)+0.7152*linear(c.g)+0.0722*linear(c.b) }
function contrast(a,b) {
    var x=luminance(a), y=luminance(b)
    return (Math.max(x,y)+0.05)/(Math.min(x,y)+0.05)
}
function solid(value) { return Qt.lighter(value || "#ff9369",1) }
function ink(ground) {
    var dark=solid("#17120f"), light=solid("#ffffff")
    return contrast(dark,ground)>=contrast(light,ground) ? dark : light
}
function mix(a,b,t) { return Qt.rgba(a.r+(b.r-a.r)*t,a.g+(b.g-a.g)*t,a.b+(b.b-a.b)*t,1) }
function seed(text) {
    var sum=0
    for (var i=0;i<text.length;i++) sum=(sum*31+text.charCodeAt(i))%9973
    return sum
}
