import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Controls
import QtQuick.Layouts
RowLayout {
    required property var calendar
    property bool annual: false
    spacing: 8
    Repeater {
        model: [-1,1]
        AbstractButton {
            id: arrow
            OrlaTip { mainText: arrow.Accessible.name }
            opacity: enabled ? 1 : Orla.disabledOpacity
            ButtonMotion { control: arrow; duration: Orla.quick }
            required property int modelData
            Layout.preferredWidth: 40; Layout.preferredHeight: 40
            Accessible.name: annual ? (modelData < 0 ? Ki.KI18n.i18nd("orla", "Previous year") : Ki.KI18n.i18nd("orla", "Next year")) : (modelData < 0 ? Ki.KI18n.i18nd("orla", "Previous month") : Ki.KI18n.i18nd("orla", "Next month"))
            enabled: modelData>0 ? calendar.year<9999 : calendar.year>1583
            onClicked: calendar.move(modelData*(annual?12:1))
            background: OrlaSurface {
                radius: Orla.cornerRadius
                color: arrow.enabled && (arrow.hovered || arrow.down) ? Orla.hover : Orla.tile
                keyboardFocus: arrow.visualFocus
                Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
            }
            contentItem: Item { Glyph { anchors.centerIn: parent; kind: arrow.modelData<0?"back":"next" } }
        }
    }
}
