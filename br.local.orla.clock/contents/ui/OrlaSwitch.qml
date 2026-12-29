import QtQuick
import "style"

Rectangle {
    id: track
    required property bool active
    required property SurfacePalette tones
    required property int duration
    implicitWidth: 40
    implicitHeight: 24
    radius: height / 2
    color: active ? tones.inverse : tones.track
    border.width: active ? 0 : 1
    border.color: Qt.alpha(tones.ink, 0.55)
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 16; height: 16; radius: width / 2
        x: track.active ? track.width - width - 4 : 4
        color: track.tones.ink
        Behavior on x { NumberAnimation { duration: track.duration; easing.type: Easing.OutCubic } }
    }
}
