import QtQuick 2.15

Item {
    id: tabs
    property var host
    readonly property var d: host.design
    readonly property Item active: words.count ? words.itemAt(host.tab) : null
    // The section that stands out without the button. While the button moves, it only changes below it.
    property int lit: 0
    Component.onCompleted: lit=host.tab
    Connections {
        target: tabs.host
        function onTabChanged() { tabs.lit=tabs.host.inTabs ? -1 : tabs.host.tab }
        function onInTabsChanged() { if (!tabs.host.inTabs) tabs.lit=tabs.host.tab }
    }
    width: row.width
    height: 50
    Row {
        id: row
        spacing: 4
        Repeater {
            id: words
            model: tabs.host.sections
            Item {
                id: tab
                readonly property bool lit: tabs.lit===index
                readonly property bool search: index===tabs.host.sections.length-1
                width: search ? 72 : word.implicitWidth+48
                height: 50
                Tint {
                    id: word
                    visible: !tab.search
                    d: tabs.d
                    face: "strong"
                    anchors.centerIn: parent
                    text: tabs.host.t(modelData)
                    color: tab.lit ? tabs.d.ink : tabs.d.muted
                }
                Repeater {
                    model: tab.search ? 2 : 0
                    Glyph {
                        anchors.centerIn: parent
                        width: 30
                        name: "search"
                        weight: 3
                        color: index ? tabs.d.ink : tabs.d.muted
                        opacity: index===(tab.lit ? 1 : 0) ? 1 : 0
                        Soft on opacity { enabled:!tabs.d.reduced; time:120 }
                    }
                }
            }
        }
    }
    // The line under the section in view grows into a button when the focus reaches it.
    Marker {
        id: button
        d: tabs.d
        shown: !!tabs.active
        target: !tabs.active ? Qt.rect(0,0,0,0) : tabs.host.inTabs ? Qt.rect(tabs.active.x,0,tabs.active.width,50) :
            Qt.rect(tabs.active.x+24,47,tabs.active.width-48,3)
        radius: tabs.host.inTabs ? 25 : 1.5
        color: tabs.host.inTabs ? tabs.d.focus : tabs.d.ink
        Mask {
            whole: button
            visible: tabs.host.inTabs || button.moving
            Repeater {
                model: tabs.host.sections
                Item {
                    readonly property Item below: words.count>index ? words.itemAt(index) : null
                    x: below ? below.x : 0
                    width: below ? below.width : 0
                    height: 50
                    Label { visible:!glass.visible; anchors.centerIn:parent; d:tabs.d; face:"strong"; color:tabs.d.focusInk; text:tabs.host.t(modelData) }
                    Glyph { id:glass; visible:index===tabs.host.sections.length-1; anchors.centerIn:parent; width:30; name:visible ? "search" : ""; weight:3; color:tabs.d.focusInk }
                }
            }
        }
    }
}
