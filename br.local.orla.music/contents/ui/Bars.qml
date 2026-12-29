pragma ComponentBehavior: Bound
import QtQuick
import "style"

Item {
    id: bars
    property bool playing: false
    property color ink: Orla.ink
    implicitWidth: 20; implicitHeight: 20
    Repeater {
        model: 3
        Rectangle {
            id: bar
            required property int index
            width: 1.75; radius: width/2
            x: (bars.width-width)/2 + (index-1)*6
            color: bars.ink
            anchors.verticalCenter: parent.verticalCenter
            height: [9,16,12][index]
            SequentialAnimation on height {
                running: bars.playing && bars.visible && Orla.duration > 0
                loops: Animation.Infinite
                NumberAnimation { to: 4; duration: 240 + bar.index*61; easing.type: Easing.InOutSine }
                NumberAnimation { to: 16; duration: 290 + bar.index*39; easing.type: Easing.InOutSine }
            }
        }
    }
}
