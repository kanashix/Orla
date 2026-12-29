import QtQuick
import "style"
import org.kde.kirigami as Kirigami

Kirigami.ShadowedRectangle {
    id: surface
    readonly property SurfacePalette tones: Orla
    property bool panelSurface: false
    property bool keyboardFocus: false
    readonly property bool focused: enabled && keyboardFocus
    property bool outlined: color.a > 0
    property color outline: tones.line
    shadow.size: panelSurface ? 12 : 4
    shadow.yOffset: panelSurface ? 2 : 1
    shadow.color: outlined ? (panelSurface ? tones.panelShadow : tones.shadow) : "transparent"

    // Keep focus visible above images and partially filled level controls.
    Rectangle {
        anchors.fill: parent
        z: 10
        visible: surface.outlined || surface.focused
        color: "transparent"
        radius: surface.radius
        border.width: surface.focused ? 2 : 1
        border.color: surface.focused ? surface.tones.focus : surface.outline
        Rectangle {
            anchors.fill: parent; anchors.margins: parent.border.width
            visible: surface.focused
            color: "transparent"; radius: Math.max(0, surface.radius - parent.border.width)
            border.color: surface.tones.focusEdge
        }
    }
}
