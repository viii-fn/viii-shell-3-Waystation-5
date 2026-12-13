import QtQuick
import QtQuick.Shapes
import "../core"

// One app tile, PS5 style: a dark glass slot with the app icon on it (no colour gradient, no gloss).
// Used by the home row, the library grid and the launch zoom.
Item {
    id: root
    property var entry: null
    property real dim: 0                 // 0 = normal, 1 = fully dimmed (unfocused)
    property real corner: Math.min(width, height) * 0.14
    property real iconScale: 0.8
    property real iconOpacity: 1
    property real tileFade: 1            // 1 = whole tile visible, 0 = slot and icon completely faded out (other tiles while a page is open)
    property real slotOpacity: 1         // extra fade for the glass slot only (the selected icon keeps its glyph in the bar)
    property real ring: 0                // 0..1: the PS5 selection ring around the tile (the home row drives it)

    readonly property bool isLib: entry !== null && entry !== undefined && entry.isLibrary === true
    readonly property bool isWall: entry !== null && entry !== undefined && entry.isWall === true
    readonly property bool isWelcome: entry !== null && entry !== undefined && entry.isWelcome === true
    readonly property bool isExplore: entry !== null && entry !== undefined && entry.isExplore === true
    readonly property real shade: iconOpacity * tileFade * (1 - 0.10 * dim)

    readonly property var pal: {
        void Apps.palettes;
        return entry ? Apps.paletteFor(entry) : Apps.fallback("none");
    }

    readonly property string src: {
        if (!entry || isLib || isWall || isWelcome || isExplore) return "";
        const p = Apps.iconPath(entry);
        if (!p) return "";
        return p.charAt(0) === "/" ? "file://" + p : p;
    }

    // the slot: PS5 glass (soft grey bottom-left -> near black top-right)
    GlassSlot {
        anchors.fill: parent
        radius: root.corner
        alpha: 1
        opacity: root.tileFade * root.slotOpacity
    }

    // selection ring: always there, only visible while the tile is focused
    GlassRing {
        readonly property real out: 3.5
        x: -out; y: -out
        width: root.width + 2 * out
        height: root.height + 2 * out
        radius: root.corner + out
        thickness: 2.5
        opacity: root.ring
        visible: opacity > 0.01
    }

    Image {
        id: img
        anchors.centerIn: parent
        width: Math.min(root.width, root.height) * root.iconScale
        height: width
        source: root.src
        sourceSize: Qt.size(128, 128)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
        opacity: root.shade
        visible: status === Image.Ready
        onStatusChanged: if (status === Image.Error) console.warn("[viii] icon failed:", root.entry ? root.entry.name : "?", root.src)
    }

    // monogram while the icon is missing / loading
    Txt {
        anchors.centerIn: parent
        visible: !root.isLib && !root.isWall && !root.isWelcome && !root.isExplore && img.status !== Image.Ready
        opacity: root.shade
        text: root.entry && root.entry.name ? String(root.entry.name).charAt(0).toUpperCase() : "?"
        font.pixelSize: Math.min(root.width, root.height) * 0.46
        font.weight: Font.DemiBold
        color: Qt.lighter(root.pal.primary, 1.15)
    }

    // library glyph: 2x2 rounded squares
    Grid {
        anchors.centerIn: parent
        visible: root.isLib
        opacity: root.shade
        columns: 2
        spacing: Math.min(root.width, root.height) * 0.06
        Repeater {
            model: 4
            Rectangle {
                required property int index
                width: Math.min(root.width, root.height) * 0.19
                height: width
                radius: width * 0.3
                color: Theme.fg
                opacity: index === 0 ? 1 : 0.72
            }
        }
    }

    // Welcome glyph: the four PlayStation button marks (square, triangle, cross, circle) drawn
    // as thin white outlines, exactly like the icon on the console's Welcome tile.
    Item {
        id: welcomeGlyph
        anchors.centerIn: parent
        visible: root.isWelcome
        opacity: root.shade
        width: 24; height: 24
        scale: Math.min(root.width, root.height) * 0.42 / 24
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            // square (top left)
            ShapePath {
                strokeWidth: 1.5
                strokeColor: Theme.fg
                fillColor: "transparent"
                capStyle: ShapePath.SquareCap
                joinStyle: ShapePath.MiterJoin
                startX: 4.6; startY: 4.6
                PathLine { x: 11.4; y: 4.6 }
                PathLine { x: 11.4; y: 11.4 }
                PathLine { x: 4.6; y: 11.4 }
                PathLine { x: 4.6; y: 4.6 }
            }
            // triangle (top right)
            ShapePath {
                strokeWidth: 1.5
                strokeColor: Theme.fg
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                startX: 17; startY: 4.1
                PathLine { x: 21; y: 11.4 }
                PathLine { x: 13; y: 11.4 }
                PathLine { x: 17; y: 4.1 }
            }
            // cross (bottom left)
            ShapePath {
                strokeWidth: 1.5
                strokeColor: Theme.fg
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                startX: 4.7; startY: 13.7
                PathLine { x: 11.3; y: 20.3 }
            }
            ShapePath {
                strokeWidth: 1.5
                strokeColor: Theme.fg
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                startX: 11.3; startY: 13.7
                PathLine { x: 4.7; y: 20.3 }
            }
            // circle (bottom right)
            ShapePath {
                strokeWidth: 1.5
                strokeColor: Theme.fg
                fillColor: "transparent"
                PathAngleArc { centerX: 17; centerY: 17; radiusX: 3.7; radiusY: 3.7; startAngle: 0; sweepAngle: 360 }
            }
        }
    }

    // Explore glyph: a compass (ring and needle), vector shapes, only created on the Explore tile
    Loader {
        anchors.centerIn: parent
        active: root.isExplore
        opacity: root.shade
        scale: Math.min(root.width, root.height) * 0.52 / 24
        sourceComponent: Shape {
            width: 24; height: 24
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 1.8
                strokeColor: Theme.fg
                fillColor: "transparent"
                PathAngleArc { centerX: 12; centerY: 12; radiusX: 10.4; radiusY: 10.4; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeWidth: -1
                fillColor: Theme.fg
                startX: 17.2; startY: 6.8
                PathLine { x: 13.5; y: 13.5 }
                PathLine { x: 10.5; y: 10.5 }
                PathLine { x: 17.2; y: 6.8 }
            }
            ShapePath {
                strokeWidth: -1
                fillColor: Qt.alpha(Theme.fg, 0.45)
                startX: 6.8; startY: 17.2
                PathLine { x: 10.5; y: 10.5 }
                PathLine { x: 13.5; y: 13.5 }
                PathLine { x: 6.8; y: 17.2 }
            }
        }
    }

    // Wallstore glyph: a shopping bag, like the PS Store tile at the left of the row
    Txt {
        anchors.centerIn: parent
        visible: root.isWall
        opacity: root.shade
        text: "\uf290"
        font.family: Theme.iconFont
        font.pixelSize: Math.min(root.width, root.height) * 0.52
        color: Theme.fg
    }
}
