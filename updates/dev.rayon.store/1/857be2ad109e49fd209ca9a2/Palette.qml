import QtQuick 2.15
import "tone.js" as Tone

QtObject {
    id: palette
    property int index: 0
    property bool reduced: false
    readonly property var names: ["Clair", "Sombre"]
    readonly property bool dark: index===1
    // Pictures of both themes cover the app during a change, so its parts take their new look at once.
    property bool changing: false

    readonly property color canvas: dark ? "#0c0c0d" : "#ffffff"
    readonly property color card: dark ? "#1c1c1f" : "#ffffff"
    readonly property color fill: dark ? "#2a2b2f" : "#f0f2f4"
    readonly property color rule: dark ? "#2a2b2f" : "#e8eaed"
    readonly property color ink: dark ? "#ffffff" : "#1e2024"
    readonly property color muted: dark ? "#a4a8b0" : "#656a72"
    readonly property color focus: "#0070eb"
    readonly property color focusInk: "#ffffff"
    readonly property color ring: dark ? "#4dafff" : "#0070eb"
    readonly property color tint: dark ? "#12283f" : "#edf7ff"
    readonly property color link: dark ? "#7cc4ff" : "#0060c8"
    readonly property color good: "#1f9d47"
    readonly property color danger: "#d92d2d"

    // A quiet wash of the app's own colour.
    function ground(app) { return Tone.mix(canvas,Tone.solid(app.accent),dark ? 0.26 : 0.2) }
    function soft(ground) { return Tone.mix(ink,ground,0.25) }

    readonly property string display: "Rayon Figtree Bold"
    readonly property string strong: "Rayon Figtree Semibold"
    readonly property string text: "Rayon Figtree Text"
    readonly property int body: 25
    readonly property int small: 21
}
