import QtQuick 2.15

// The theme in use, with its fonts.
Palette {
    // After a change, the parts out of view take the new colours one at a time, a frame for each. This counts them.
    readonly property int parts: 8
    property int painted: parts
    onIndexChanged: painted=0
    readonly property bool ready: {
        for (var i=0;i<faces.length;i++) if (faces[i].status===FontLoader.Loading) return false
        return true
    }
    property list<FontLoader> faces: [
        FontLoader { source:"Figtree-Bold.ttf" },
        FontLoader { source:"Figtree-Semibold.ttf" },
        FontLoader { source:"Figtree-Text.ttf" }
    ]
}
