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
        case "month": return "M3 5H21V21H3ZM3 10H21M7 3V7M17 3V7M7 14h.1M12 14h.1M17 14h.1M7 18h.1M12 18h.1"
        case "events": return "M4 4H20V21H4ZM8 2V6M16 2V6M4 9H20M8 15L11 18L16 12"
        case "year": return "M2 4H22V20H2ZM2 12H22M9 4V20M15 4V20"
        case "back": return "M15 5L8 12L15 19"
        case "next": return "M9 5L16 12L9 19"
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
