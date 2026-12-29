import QtQuick
import QtQuick.Shapes

Rectangle {
    id: box
    required property bool chosen
    required property color ink
    required property color inverse
    required property int duration
    implicitWidth: 16
    implicitHeight: 16
    radius: 4
    color: chosen ? inverse : "transparent"
    border.width: chosen ? 0 : 1
    border.color: Qt.alpha(ink, 0.72)
    Shape {
        anchors.fill: parent
        opacity: box.chosen ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: box.duration; easing.type: Easing.OutCubic } }
        ShapePath {
            strokeColor: box.ink
            strokeWidth: 2
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: "transparent"
            startX: 4; startY: 8
            PathLine { x: 7; y: 11 }
            PathLine { x: 12; y: 5 }
        }
    }
}
