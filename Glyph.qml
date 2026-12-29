import QtQuick
import QtQuick.Shapes

Item {
    id: icon
    required property string kind
    property color ink
    implicitWidth: 20
    implicitHeight: 20

    function outline(name: string): string {
        switch (name) {
        case "orla":
            return "M12 1.2C8.2 1.2 6.4 3.8 6.1 7.3C5.9 10.5 2.2 12.3 1.5 16.7"
                 + "Q1.2 19.2 3.3 17.7L5 16.1Q5 18.3 6.3 20L4.7 21.1"
                 + "Q3.5 22.6 5.7 22.6H9.6L12 21.6L14.4 22.6H18.3Q20.5 22.6 19.3 21.1"
                 + "L17.7 20Q19 18.3 19 16.1L20.7 17.7Q22.8 19.2 22.5 16.7"
                 + "C21.8 12.3 18.1 10.5 17.9 7.3C17.6 3.8 15.8 1.2 12 1.2Z"
                 + "M8.5 6.5a1.15 1.5 0 1 0 2.3 0a1.15 1.5 0 1 0-2.3 0Z"
                 + "M13.2 6.5a1.15 1.5 0 1 0 2.3 0a1.15 1.5 0 1 0-2.3 0Z"
                 + "M9.3 9.6Q12 7.3 14.7 9.6L12 11.5Z"
                 + "M7.5 16.7Q7.5 14.1 9.4 12.1L12 13.7L14.6 12.1Q16.5 14.1 16.5 16.7"
                 + "C16.5 20.8 7.5 20.8 7.5 16.7Z"
        case "volume": return "M3 9H7L12 5V19L7 15H3ZM16 9Q19 12 16 15M19 6Q25 12 19 18"
        case "muted": return "M3 9H7L12 5V19L7 15H3ZM16 10L21 15M16 15L21 10"
        case "mouse": return "M5 9a7 7 0 0 1 14 0v6a7 7 0 0 1-14 0ZM12 6V9"
        case "keyboard": return "M4 5H20Q22 5 22 7V17Q22 19 20 19H4Q2 19 2 17V7Q2 5 4 5ZM6 9h.1M10 9h.1M14 9h.1M18 9h.1M6 12h.1M10 12h.1M14 12h.1M18 12h.1M8 15h8"
        case "notifications": return "M4 17Q6 14 6 10V9a6 6 0 0 1 12 0V10Q18 14 20 17ZM10 20Q12 23 14 20"
        case "grid": return "M3 3H10V10H3ZM14 3H21V10H14ZM3 14H10V21H3ZM14 14H21V21H14Z"
        case "cpu": return "M5 5H19V19H5ZM9 9H15V15H9ZM9 2V5M15 2V5M9 19V22M15 19V22M2 9H5M2 15H5M19 9H22M19 15H22"
        case "mix": return "M3 6H12M16 6H21M14 4V8M3 12H7M11 12H21M9 10V14M3 18H13M17 18H21M15 16V20"
        case "lock": return "M5 10H19V21H5ZM8 10V7a4 4 0 0 1 8 0V10M12 14V17"
        case "settings": return "M10 2H14L15 5L17 6L20 5L22 9L19.5 11V13L22 15L20 19L17 18L15 19L14 22H10L9 19L7 18L4 19L2 15L4.5 13V11L2 9L4 5L7 6L9 5ZM9 12a3 3 0 1 0 6 0a3 3 0 1 0-6 0Z"
        case "power": return "M12 2V12M6 6A9 9 0 1 0 18 6"
        case "wifi": return "M2 8Q12 -1 22 8M5 12Q12 5 19 12M8.5 15.5Q12 12 15.5 15.5M11.5 19H12.5"
        case "network": return "M9 3H15V9H9ZM12 9V13M5 16V13H19V16M2 16H8V21H2ZM16 16H22V21H16Z"
        case "display": return "M4 4H20Q22 4 22 6V16H2V6Q2 4 4 4ZM12 16V20M8 20H16"
        case "dark": return "M12 2A10 10 0 1 0 12 22A10 10 0 1 0 12 2ZM12 2V22"
        case "night": return "M20.5 15A9.5 9.5 0 0 1 9 3A9.5 9.5 0 1 0 20.5 15Z"
        case "awake": return "M3 9H17V14Q17 19 12 19H8Q3 19 3 14ZM17 10H19A3 3 0 0 1 19 16H17M7 3V5M12 3V5"
        case "mic": return "M9 5A3 3 0 0 1 15 5V11A3 3 0 0 1 9 11ZM5 11A7 7 0 0 0 19 11M12 18V22"
        case "micOff": return "M3 3L21 21M10 3A3 3 0 0 1 15 5V10M9 9V11Q9 14 13 14M5 11Q6 20 16 17M19 11L18.5 13M12 18V22"
        case "sun": return "M7 12a5 5 0 1 0 10 0a5 5 0 1 0-10 0ZM12 2V4M12 20V22M2 12H4M20 12H22M5 5L6.5 6.5M17.5 17.5L19 19M5 19L6.5 17.5M17.5 6.5L19 5"
        case "back": return "M3 12H21M11 4L3 12L11 20"
        case "next": return "M9 5L16 12L9 19"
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
            strokeWidth: icon.kind === "orla" ? -1 : 2.1
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: icon.kind === "orla" ? icon.ink : "transparent"
            fillRule: ShapePath.OddEvenFill
            PathSvg { path: icon.outline(icon.kind) }
        }
    }
}
