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
        case "ram": return "M3 6H21V18H3ZM8 10V14M12 10V14M16 10V14M8 18V21M16 18V21M8 3V6M16 3V6"
        case "disk": return "M3 10H21V19H3ZM3 10L6 5H18L21 10M16 14H17"
        case "temp": return "M9 13V5a3 3 0 0 1 6 0V13A5 5 0 1 1 9 13ZM12 11V17"
        case "swap": return "M3 7H20L16 3M20 7L16 11M21 17H4L8 13M4 17L8 21"
        case "now": return "M3 18A10 10 0 1 1 21 18ZM12 14L18 8M6 13h.1M12 8h.1"
        case "graph": return "M3 15L9 7L14 12L21 4M3 20H21"
        case "list": return "M3 6H4M8 6H21M3 12H4M8 12H21M3 18H4M8 18H21"
        case "up": return "M12 21V3M5 10L12 3L19 10"
        case "down": return "M12 3V21M5 14L12 21L19 14"
        case "close": return "M5 5L19 19M19 5L5 19"
        case "cpu": return "M5 5H19V19H5ZM9 9H15V15H9ZM9 2V5M15 2V5M9 19V22M15 19V22M2 9H5M2 15H5M19 9H22M19 15H22"
        case "clock": return "M2 12a10 10 0 1 0 20 0a10 10 0 1 0-20 0ZM12 6V12L16 15"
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
