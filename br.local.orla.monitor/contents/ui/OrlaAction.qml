import QtQuick
import QtQuick.Controls
import "style"

Button {
    id: action
    property bool emphasis: false
    OrlaTip { mainText: action.text }
    font: Orla.fonts.label
    opacity: enabled ? 1 : Orla.disabledOpacity
    ButtonMotion { control: action; duration: Orla.quick }
    contentItem: Text {
        text: action.text
        font: action.font
        color: action.emphasis ? Orla.inverse : Orla.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    background: OrlaSurface {
        radius: Orla.cornerRadius
        color: Orla.action(action.emphasis, action.enabled && (action.hovered || action.down))
        keyboardFocus: action.visualFocus
        Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
    }
}
