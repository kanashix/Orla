import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "style"

AbstractButton {
    id: pill
    OrlaTip { mainText: pill.toggleMode ? pill.Accessible.description : pill.text }
    font: Orla.fonts.label
    opacity: enabled ? 1 : Orla.disabledOpacity
    ButtonMotion { control: pill; duration: Orla.quick }
    property bool toggleMode: false
    property bool choiceMode: false
    Accessible.role: toggleMode ? Accessible.Switch : choiceMode ? Accessible.RadioButton : Accessible.Button
    Accessible.checkable: toggleMode || choiceMode
    checked: (toggleMode || choiceMode) && emphasis
    Accessible.checked: checked
    property bool emphasis: false
    property string symbol: ""
    property bool showText: true
    Layout.fillWidth: true
    Layout.preferredHeight: Orla.tabSize
    Accessible.name: text
    background: OrlaSurface {
        radius: Orla.cornerRadius
        color: Orla.action(pill.emphasis, pill.enabled && (pill.hovered || pill.down))
        keyboardFocus: pill.visualFocus
        Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
    }
    contentItem: Item {
        OrlaSwitch {
            visible: pill.toggleMode
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right; anchors.rightMargin: Orla.inset
            active: pill.emphasis; tones: Orla; duration: Orla.quick
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            x: pill.toggleMode ? Orla.inset : Math.round((parent.width - width) / 2)
            spacing: Orla.gap
            OrlaCheck {
                visible: pill.choiceMode
                anchors.verticalCenter: parent.verticalCenter
                chosen: pill.emphasis
                ink: Orla.ink; inverse: Orla.inverse; duration: Orla.quick
            }
            Glyph {
                anchors.verticalCenter: parent.verticalCenter
                visible: pill.symbol !== ""
                kind: pill.symbol
                ink: label.color
            }
            Text {
                id: label
                anchors.verticalCenter: parent.verticalCenter
                visible: pill.showText && (!pill.symbol || pill.width >= 96)
                text: pill.text
                width: Math.min(implicitWidth, Math.max(1,pill.width-(pill.symbol || pill.choiceMode ? 40 : 16)))
                font: pill.font
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 10
                color: pill.emphasis ? Orla.inverse : Orla.ink
            }
        }
    }
}
