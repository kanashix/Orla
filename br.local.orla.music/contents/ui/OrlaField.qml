import QtQuick
import "style"

OrlaSurface {
    required property bool hovered
    radius: Orla.cornerRadius
    color: hovered && !keyboardFocus ? Orla.hover : Orla.tile
    outline: Qt.alpha(Orla.ink, hovered ? 0.48 : 0.28)
    Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
    Behavior on outline { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
}
