import QtQuick
import QtQuick.Shapes
import "style"

Item {
    id: icon
    required property string kind
    property color ink: Orla.ink
    implicitWidth: 20
    implicitHeight: 20

    function outline(name: string): string {
        switch (name) {
        case "wave": return "M3 10V14M7.5 6V18M12 3V21M16.5 6V18M21 10V14"
        case "lyrics": return "M12 4H3V21H18V18M7 9H11M7 14H10M18 13V4L22 3M18 13a2.5 2.5 0 1 0-5 0a2.5 2.5 0 1 0 5 0Z"
        case "bars": return "M5 20V11M12 20V4M19 20V8"
        case "play": return "M6 3L21 12L6 21Z"
        case "pause": return "M8 4V20M16 4V20"
        case "previous": return "M19 5L8 12L19 19ZM4 5V19"
        case "next": return "M5 5L16 12L5 19ZM20 5V19"
        case "shuffle": return "M3 5H6L16 19H21M3 19H6L10 14M14 10L17 5H21M18 2L21 5L18 8M18 16L21 19L18 22"
        case "repeat": return "M3 10V9Q3 5 7 5H21L18 2M21 5L18 8M21 14V15Q21 19 17 19H3L6 16M3 19L6 22"
        case "mix": return "M3 6H12M16 6H21M14 4V8M3 12H7M11 12H21M9 10V14M3 18H13M17 18H21M15 16V20"
        case "volume": return "M3 9H7L12 5V19L7 15H3ZM16 9Q19 12 16 15M19 6Q25 12 19 18"
        case "muted": return "M3 9H7L12 5V19L7 15H3ZM16 10L21 15M16 15L21 10"
        case "grid": return "M3 3H10V10H3ZM14 3H21V10H14ZM3 14H10V21H3ZM14 14H21V21H14Z"
        case "once": return "M3 10V9Q3 5 7 5H21L18 2M21 5L18 8M21 14V15Q21 19 17 19H3L6 16M3 19L6 22M11 11L13 9V15"
        default: return ""
        }
    }

    Shape {
        anchors.centerIn: parent
        width: 24; height: 24
        scale: Math.min(icon.width, icon.height) / 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: icon.ink
            strokeWidth: 2.1
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: "transparent"
            PathSvg { path: icon.outline(icon.kind) }
        }
    }
}
