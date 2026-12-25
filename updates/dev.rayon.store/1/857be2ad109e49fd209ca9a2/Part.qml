import QtQuick 2.15

// Builds its content the first time it is needed, and keeps it.
Loader {
    property bool needed: false
    active: false
    visible: needed
    onNeededChanged: if (needed) active=true
}
