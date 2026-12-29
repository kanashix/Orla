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
        case "clock": return "M2 12a10 10 0 1 0 20 0a10 10 0 1 0-20 0ZM12 6V12L16 15"
        case "chronometer": return "M4 14a8 8 0 1 0 16 0a8 8 0 1 0-16 0ZM9 2H15M12 2V6M18 8L20 6M12 14L15 11"
        case "timer": return "M5 3H19M5 21H19M6 3V6Q6 9 12 12Q18 15 18 18V21M18 3V6Q18 9 12 12Q6 15 6 18V21"
        case "minus": return "M4 12H20"
        case "notifications": return "M4 17Q6 14 6 10V9a6 6 0 0 1 12 0V10Q18 14 20 17ZM10 20Q12 23 14 20"
        case "plus": return "M4 12H20M12 4V20"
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
