import QtQuick 2.15

// Line icons on a 24-unit grid. Every stroke is [x1, y1, x2, y2].
Item {
    id: glyph
    property string name
    property color color: "white"
    property real weight: 2.6
    width: 24
    height: width
    Rectangle {
        visible: glyph.name==="search"
        x: glyph.width*0.12
        y: x
        width: glyph.width*0.62
        height: width
        radius: width/2
        color: "transparent"
        border.width: glyph.weight*glyph.width/24
        border.color: glyph.color
        antialiasing: true
    }
    Repeater {
        model: ({
            search: [[16,16,21,21]],
            plus: [[12,4,12,20],[4,12,20,12]],
            close: [[6,6,18,18],[18,6,6,18]],
            left: [[15,5,8,12],[8,12,15,19]],
            right: [[9,5,16,12],[16,12,9,19]],
            up: [[5,15,12,8],[12,8,19,15]],
            down: [[5,9,12,16],[12,16,19,9]],
            check: [[5,12.5,10,17.5],[10,17.5,19,7.5]],
            alert: [[12,5,12,13],[12,19,12,19]],
            info: [[12,5,12,5],[12,11,12,19]],
            folder: [[3,6,3,18],[3,18,21,18],[21,18,21,9],[21,9,12,9],[12,9,9.5,6],[9.5,6,3,6]],
            space: [[4,10,4,16],[4,16,20,16],[20,16,20,10]],
            erase: [[9,5,2,12],[2,12,9,19],[9,5,22,5],[22,5,22,19],[22,19,9,19],[11.5,9.5,16.5,14.5],[16.5,9.5,11.5,14.5]]
        })[glyph.name] || []
        Rectangle {
            readonly property real unit: glyph.width/24
            readonly property real dx: modelData[2]-modelData[0]
            readonly property real dy: modelData[3]-modelData[1]
            width: (Math.sqrt(dx*dx+dy*dy)+glyph.weight)*unit
            height: glyph.weight*unit
            radius: height/2
            x: (modelData[0]+modelData[2])/2*unit-width/2
            y: (modelData[1]+modelData[3])/2*unit-height/2
            rotation: Math.atan2(dy,dx)*180/Math.PI
            antialiasing: true
            color: glyph.color
        }
    }
}
