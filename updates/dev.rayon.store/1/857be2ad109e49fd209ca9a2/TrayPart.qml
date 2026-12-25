import QtQuick 2.15

// A piece of the tray that some steps share. It stays in place between them and fades for the others.
Item {
    id: part
    property bool shown: false
    property bool moving: false
    width: parent.width
    height: parent.height
    opacity: shown ? 1 : 0
    visible: shown || fade.running
    Soft on opacity { id:fade; enabled:part.moving }
}
