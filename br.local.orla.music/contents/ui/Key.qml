import QtQuick
import "style"
import QtQuick.Controls
import QtQuick.Layouts

Button {
    id: key
    OrlaTip { mainText: key.text }
    opacity: enabled ? 1 : Orla.disabledOpacity
    ButtonMotion { control: key; duration: Orla.quick }
    required property string glyph
    property bool active: false
    property bool caption: false
    property color ink: active ? Orla.inverse : Orla.ink
    implicitHeight: 48
    implicitWidth: 56
    Accessible.name: text
    hoverEnabled: true
    background: OrlaSurface {
        radius: Orla.cornerRadius
        color: Orla.action(key.active, key.enabled && (key.hovered || key.down))
        Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
        keyboardFocus: key.visualFocus
    }
    contentItem: Item {
        Row {
            anchors.centerIn: parent
            spacing: 8
            Glyph {
                anchors.verticalCenter: parent.verticalCenter
                kind: key.glyph
                ink: key.ink
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: key.caption && key.width > implicitWidth + 48
                color: key.ink
                text: key.text
                font: Orla.fonts.tab
            }
        }
    }
}
