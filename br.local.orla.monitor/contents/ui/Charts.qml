import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts

ColumnLayout {
    id: charts
    required property var readings
    spacing: 8
    Repeater {
        model: ["CPU","RAM","Temp."]
        OrlaSurface {
            id: card
            Accessible.role: Accessible.StaticText
            Accessible.name: [Ki.KI18n.i18nd("orla", "Processor"), Ki.KI18n.i18nd("orla", "Memory"), Ki.KI18n.i18nd("orla", "CPU temperature")][index] + ", " +
                             (level == null ? Ki.KI18n.i18nd("orla", "no reading") : Math.round(level) + (index === 2 ? Ki.KI18n.i18nd("orla", " degrees Celsius") : Ki.KI18n.i18nd("orla", " percent")))
            required property int index
            required property string modelData
            readonly property var level: [charts.readings.cpu,charts.readings.ram,charts.readings.temp][index]
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 1
            radius: Orla.cornerRadius
            color: Orla.tile
            RowLayout {
                anchors.fill: parent; anchors.margins: 16
                spacing: 16
                Column {
                    Layout.preferredWidth: 88
                    spacing: 4
                    Text { text: card.modelData; font: Orla.fonts.panel; color: Orla.secondary }
                    Text {
                        text: card.level==null?"—":Math.round(card.level)+(card.index===2?"°":"%")
                        width: parent.width; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 14
                        font: Orla.fonts.value; color: Orla.ink
                    }
                }
                Canvas {
                    readonly property color inkColor: Orla.ink
                    onInkColorChanged: requestPaint()
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    property var samples: charts.readings.history
                    onSamplesChanged: if(visible) requestPaint()
                    onVisibleChanged: if(visible) requestPaint()
                    onPaint: {
                        const c=getContext("2d")
                        c.reset()
                        const step=(width-6)/Math.max(1,samples.length-1)
                        const points=samples.map((v,i)=>[width-3-(samples.length-1-i)*step,v[card.index]])
                        const max=card.index===2 ? 110 : 100
                        const y=n=>height-4-(height-8)*Math.min(1,Math.max(0,n/max))
                        const g=c.createLinearGradient(0,0,0,height)
                        g.addColorStop(0,Qt.alpha(Orla.ink,0.32).toString());g.addColorStop(1,Qt.alpha(Orla.ink,0).toString())
                        c.lineWidth=2.5;c.lineJoin="round";c.strokeStyle=Orla.ink
                        let start=0
                        while(start<points.length){
                            if(points[start][1]===null){start++;continue}
                            let end=start
                            c.beginPath(); c.moveTo(points[start][0],y(points[start][1]))
                            while(end+1<points.length && points[end+1][1]!==null){end++;c.lineTo(points[end][0],y(points[end][1]))}
                            c.stroke()
                            c.lineTo(points[end][0],height);c.lineTo(points[start][0],height)
                            c.closePath();c.fillStyle=g;c.fill()
                            c.beginPath();c.arc(points[end][0],y(points[end][1]),2.5,0,7);c.fillStyle=Orla.ink;c.fill()
                            start=end+1
                        }
                    }
                }
            }
        }
    }
}
