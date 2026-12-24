import QtQuick 2.15

Row {
    property alias button: key.text
    property alias action: caption.text

    spacing: 10

    Rectangle {
        width: Math.max(36, key.implicitWidth + 16)
        height: 31
        radius: 7
        color: "#bc34394c"

        Label {
            id: key

            anchors.centerIn: parent
            font.pixelSize: 18
            font.styleName:"Bold"
        }

    }

    Label {
        id: caption

        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 20
        color: "#c8ccdc"
    }

}
