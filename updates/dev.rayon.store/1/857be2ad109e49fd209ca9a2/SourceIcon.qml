import QtQuick 2.15
import "tone.js" as Tone

Round {
    property var d
    property var source: ({})
    readonly property var hues: ["#7a4fd6","#b8452a","#0b7f86","#c2347b","#4a6078"]
    color: source.add ? d.focus : source.builtIn ? d.fill : source.local ? d.good : hues[Tone.seed(source.url || "")%hues.length]
    glyph: source.add ? "plus" : source.local ? "folder" : ""
    letter: source.url && !source.builtIn ? (source.name || "").slice(0,1).toUpperCase() : ""
    picture: source.builtIn ? "sun.png" : ""
}
