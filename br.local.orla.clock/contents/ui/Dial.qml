pragma ComponentBehavior: Bound
import QtQuick
import "style"

OrlaSurface {
    id: dial
    required property date now
    property bool compact: false
    readonly property real unit: width / 240
    radius: width/2
    color: compact ? "transparent" : Orla.tile
    border.width: compact ? 2 : 0
    border.color: compact ? Orla.ink : Orla.line
    antialiasing: true
    Behavior on color { ColorAnimation { duration: Orla.duration } }

    Repeater {
        model: dial.compact ? 0 : 60
        Item {
            id: tick
            required property int index
            anchors.fill: parent
            rotation: index * 6
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 10 * dial.unit
                width: (tick.index % 5 === 0 ? 3 : 1.5) * dial.unit
                height: (tick.index % 5 === 0 ? 12 : 5) * dial.unit
                radius: width/2
                color: tick.index % 5 === 0 ? Orla.ink : Orla.track
                antialiasing: true
            }
        }
    }
    Repeater {
        model: dial.compact ? 0 : 4
        Text {
            required property int index
            x: (parent.width - width)/2 + [0,1,0,-1][index]*79*dial.unit
            y: (parent.height - height)/2 + [-1,0,1,0][index]*79*dial.unit
            text: [12,3,6,9][index]
            font: Orla.fonts.make(16 * dial.unit, Font.DemiBold)
            color: Orla.secondary
        }
    }
    Repeater {
        model: dial.compact ? 2 : 3
        Item {
            id: hand
            required property int index
            anchors.fill: parent
            rotation: index === 0 ? (dial.now.getHours()%12)*30 + dial.now.getMinutes()/2
                    : index === 1 ? dial.now.getMinutes()*6 + (dial.compact ? 0 : dial.now.getSeconds()/10)
                    : dial.now.getSeconds()*6
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: dial.compact ? 1.75 : [8,5,2][hand.index]*dial.unit
                height: dial.compact ? [4,6][hand.index] : [56,87,121][hand.index]*dial.unit
                y: parent.height/2 - height + (hand.index === 2 ? 20*dial.unit : width/2)
                radius: width/2
                antialiasing: true
                color: hand.index === 2 ? Orla.secondary : Orla.ink
            }
        }
    }
    Rectangle {
        visible: !dial.compact
        anchors.centerIn: parent
        width: 13*dial.unit; height: width; radius: width/2
        color: Orla.inverse
        border.width: 4*dial.unit
        border.color: Orla.ink
    }
}
