import QtQuick
import QtQuick.Shapes
import "."

// A small line glyph for a battery-carrying device: the PS5 controller for a gamepad, a laptop for the
// internal battery, and a plain battery for anything else. Drawn from a 24x24 SVG path so it needs no icon font.
Item {
    id: root

    property string kind: "device"          // laptop | gamepad | device
    property color color: Theme.fg
    property real size: 24

    width: size
    height: size

    readonly property string d: {
        switch (kind) {
        // screen + base line
        case "laptop": return "M5 4 H19 A2 2 0 0 1 21 6 V15 H3 V6 A2 2 0 0 1 5 4 Z M2 18.5 H22";
        // DualSense-style body with a d-pad and two face buttons
        case "gamepad": return "M7.5 7 C5.2 7 4.4 8.6 3.8 11 L2.6 15.4 C2.1 17.4 3.3 19 5.2 19 C6.7 19 7.5 18 8.5 16.6 C9.2 15.6 10 15.2 11.2 15.2 H12.8 C14 15.2 14.8 15.6 15.5 16.6 C16.5 18 17.3 19 18.8 19 C20.7 19 21.9 17.4 21.4 15.4 L20.2 11 C19.6 8.6 18.8 7 16.5 7 Z M8.6 10.4 V13.2 M7.2 11.8 H10 M16.4 11.2 H16.41 M18.2 13 H18.21";
        default:        return "M3 8 H18 A1.5 1.5 0 0 1 19.5 9.5 V14.5 A1.5 1.5 0 0 1 18 16 H3 A1.5 1.5 0 0 1 1.5 14.5 V9.5 A1.5 1.5 0 0 1 3 8 Z M21.5 10.8 V13.2";
        }
    }

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: root.kind === "gamepad" ? 1.5 : 1.7
            strokeColor: root.color
            fillColor: root.kind === "gamepad" ? Qt.rgba(root.color.r, root.color.g, root.color.b, 0.14) : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.d }
        }
    }
}
