import QtQuick
import "style"

Item {
    id: ring
    property color ink: Orla.ink
    required property string kind
    required property var percent
    implicitWidth: 40
    implicitHeight: 40
    Canvas {
        readonly property color inkColor: ring.ink
        readonly property color trackColor: Qt.alpha(ring.ink, Orla.track.a)
        onTrackColorChanged: requestPaint()
        onInkColorChanged: requestPaint()
        id: circle
        anchors.fill: parent
        property var level: ring.percent
        onLevelChanged: requestPaint()
        onPaint: {
            const c=getContext("2d")
            c.reset()
            const r=width/2
            c.lineWidth=1.75
            c.lineCap="round"
            function stroke(color, fraction) {
                c.strokeStyle=color
                c.beginPath()
                c.arc(r,r,r-c.lineWidth*.6,-Math.PI/2,2*Math.PI*fraction-Math.PI/2)
                c.stroke()
            }
            stroke(trackColor,1)
            if(level>0) stroke(inkColor,Math.min(1,level/100))
        }
    }
    Glyph { kind: ring.kind; ink: ring.ink; anchors.centerIn: parent }
}
