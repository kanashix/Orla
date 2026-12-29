import QtQuick
import "style"
import QtQuick.Templates as T

Item {
    id: meter
    readonly property SurfacePalette tones: Orla
    readonly property int duration: Orla.quick
    property T.Slider control
    property real fraction: control ? control.position : 0
    readonly property real amount: Number.isFinite(fraction) ? Math.max(0, Math.min(1, fraction)) : 0
    readonly property bool highlighted: !!control && control.enabled && (control.hovered || control.pressed || control.visualFocus)
    implicitHeight: 8
    opacity: control && !control.enabled ? tones.disabledOpacity : 1
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: meter.tones.track
    }
    Rectangle {
        id: fill
        height: parent.height
        width: parent.width * meter.amount
        x: meter.control?.mirrored ? parent.width - width : 0
        radius: height / 2
        color: meter.tones.ink
    }
    Rectangle {
        visible: !!meter.control && meter.control.enabled
        anchors.verticalCenter: parent.verticalCenter
        x: (meter.control?.mirrored ? fill.x : fill.width) - width / 2
        width: meter.highlighted ? 16 : 12
        height: width
        radius: width / 2
        color: meter.tones.ink
        border.width: meter.control?.visualFocus ? 2 : 1
        border.color: meter.control?.visualFocus ? meter.tones.focus : meter.tones.base
        Behavior on width { NumberAnimation { duration: meter.duration; easing.type: Easing.OutCubic } }
    }
}
