import QtQuick 2.15

Item {
    id:page
    property var host
    readonly property bool shelf:host.tab===0 || !!host.catalog
    readonly property var app:host.current
    readonly property string hero:shelf && app.background ? app.background : ""
    readonly property string frost:shelf && hero && app.frost ? app.frost : ""
    readonly property color accent:app.accent || "#303650"
    readonly property bool details:host.screen==="confirm" || host.screen==="gallery"
    readonly property real intensity:host.screen==="keyboard"?0:details?0.91:!host.browsing?0.23:1
    property int front:0
    function select(){
        if(!hero)return
        var current=layers.itemAt(front)
        var next=layers.itemAt(1-front)
        if (!next || !current || current.source.toString()===hero) return
        next.source=hero
        if(next.status===Image.Ready)front=next.layerIndex
    }
    onHeroChanged:select()
    Component.onCompleted:Qt.callLater(select)
    Rectangle {anchors.fill:parent;color:"#0b0d18"}
    Item {
        x:380;width:900;height:560
        opacity:page.hero? page.intensity : 0
        Behavior on opacity {OpacityAnimator {duration:160;easing.type:Easing.Bezier;easing.bezierCurve:[0.23,1,0.32,1,1,1]}}
        Repeater {
            id:layers
            model:2
            Image {
                readonly property int layerIndex:index
                width:900;height:560
                asynchronous:true
                sourceSize:Qt.size(900,560)
                fillMode:Image.PreserveAspectCrop
                clip:true
                z:page.front===index ? 1 : 0
                opacity:source.toString()===page.hero && status===Image.Ready ? 1 : 0
                Behavior on opacity {OpacityAnimator {duration:140;easing.type:Easing.Bezier;easing.bezierCurve:[0.23,1,0.32,1,1,1]}}
                onStatusChanged:if(source.toString()===page.hero && status===Image.Ready)page.front=index
            }
        }
        Rectangle {
            z:2;anchors.fill:parent
            gradient:Gradient {
                orientation:Gradient.Horizontal
                GradientStop {position:0;color:"#0b0d18"}
                GradientStop {position:0.21;color:"#ee0b0d18"}
                GradientStop {position:0.46;color:"#000b0d18"}
            }
        }
        Rectangle {
            z:2;anchors.fill:parent
            gradient:Gradient {
                GradientStop {position:0;color:"#bc0b0d18"}
                GradientStop {position:0.27;color:"#000b0d18"}
                GradientStop {position:page.details?0.47:0.68;color:"#000b0d18"}
                GradientStop {position:0.795;color:"#0b0d18"}
            }
        }
    }
    Rectangle {
        width:parent.width
        height:160
        visible:host.browsing && !!page.hero
        gradient:Gradient {
            GradientStop {position:0;color:"#ce0b0d18"}
            GradientStop {position:0.62;color:"#ac0b0d18"}
            GradientStop {position:1;color:"transparent"}
        }
    }
    // One continuous wash avoids clip edges as individual tiles scale.
    Item {
        y:445;width:parent.width;height:275
        opacity:page.frost ? page.intensity : 0
        Image {
            anchors.fill:parent
            asynchronous:true
            smooth:true
            sourceSize:Qt.size(90,56)
            source:page.frost
            opacity:status===Image.Ready ? 0.72 : 0
            Behavior on opacity {OpacityAnimator {duration:160}}
        }
        Rectangle {
            anchors.fill:parent
            gradient:Gradient {
                GradientStop {position:0;color:"#0b0d18"}
                GradientStop {position:0.34;color:"#240b0d18"}
                GradientStop {position:0.83;color:"#0b0d18"}
            }
        }
    }
    Rectangle {
        anchors.fill:parent
        opacity:page.shelf && page.hero ? 0.13 : 0
        gradient:Gradient {
            GradientStop {position:0.42;color:"transparent"}
            GradientStop {position:0.75;color:page.accent}
            GradientStop {position:1;color:"transparent"}
        }
    }
}
