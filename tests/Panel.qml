import QtQuick
import "../br.local.orla.music/contents/ui" as Music
import "../br.local.orla.monitor/contents/ui" as Monitor
import "../br.local.orla.dates/contents/ui" as Dates

Window {
    visible: true
    width: 800
    height: 600
    Item { id: bar; width: 200; height: 36 }
    Music.OrlaPopup { id: player; visualParent: bar; mainItem: Loader { width: 200; height: 160 } }
    Monitor.OrlaPopup { id: monitor; visualParent: bar; mainItem: Loader { width: 200; height: 160 } }
    Dates.OrlaPopup { id: dates; visualParent: bar; mainItem: Loader { width: 200; height: 160 } }
    Timer {
        interval: 64
        running: true
        repeat: true
        property int step: 0
        onTriggered: {
            const panels = [player, monitor, dates]
            const order = [0,1,2,0,2,1,0,0]
            const next = order[step]
            panels[next].toggle()
            const expected = step === order.length-1 ? -1 : next
            for (let i=0; i<3; ++i) {
                if (panels[i].visible !== (i===expected)) {
                    console.error("FAIL",step,i)
                    Qt.exit(1)
                    return
                }
            }
            if (++step===order.length) {
                console.log("PASS: six switches and toggle")
                Qt.quit()
            }
        }
    }
}
