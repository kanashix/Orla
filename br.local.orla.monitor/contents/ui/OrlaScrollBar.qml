import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Templates as T

T.ScrollBar {
    id: bar
    Accessible.name: Ki.KI18n.i18nd("orla", "Vertical scrolling")
    readonly property color ink: Orla.ink
    readonly property int duration: Orla.quick
    readonly property int gutter: size < 1 && policy !== T.ScrollBar.AlwaysOff ? implicitWidth : 0
    implicitWidth: 16
    minimumSize: height > 0 ? Math.min(1, 24 / height) : 0
    policy: T.ScrollBar.AsNeeded
    visible: gutter > 0
    hoverEnabled: true
    z: 2

    contentItem: Item {
        Rectangle {
            anchors.centerIn: parent
            width: bar.hovered || bar.pressed ? 8 : 4
            height: parent.height
            radius: width / 2
            color: bar.ink
            opacity: bar.pressed ? 0.88 : bar.hovered ? 0.72 : bar.active ? 0.60 : 0.44
            Behavior on width { NumberAnimation { duration: bar.duration; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: bar.duration; easing.type: Easing.OutCubic } }
        }
    }
}
