import QtQuick
import "../br.local.orla.music/contents/ui" as Music

Window {
    width: 456; height: 320; visible: true; color: "#26272a"
    Music.Words { id: words; anchors.fill: parent }
    Component.onCompleted: {
        words.input = Array.from({length:50}, (_,i)=>"[00:"+i+"]"+(i===2 ? "O verso ocupa duas linhas e continua no centro da janela." : "Verso de teste "+i)).join("\n")
        words.apply()
    }
    Timer {
        running: true; repeat: true; interval: 450
        property int step: 0
        property real startY
        onTriggered: {
            const list = Array.from(words.children).find(c=>c instanceof ListView)
            const item = list.itemAtIndex(words.current)
            if (step === 1) {
                console.log("motion",startY,list.contentY)
                if (!(list.contentY > startY && list.contentY < item.y+(item.height-list.height)/2)) Qt.exit(1)
                interval=450
            } else if (step === 8) {
                if (!list.interactive || words.current !== -1) Qt.exit(1)
                else { console.log("PASS"); Qt.quit() }
            } else {
                const delta = item ? item.y+(item.height-list.height)/2-list.contentY : Infinity
                console.log(step, words.current, delta, item?.height, item?.scale)
                if (Math.abs(delta)>1 || !(item?.scale>1)) { Qt.exit(1); return }
                if (step===0) { startY=list.contentY; interval=150; words.seconds=1 }
                if (step===2) words.seconds=2
                if (step===3) words.seconds=49
                if (step===4) words.seconds=12
                if (step===5) words.width=320
                if (step===6) words.seconds=0
                if (step===7) { words.input="Texto simples"; words.apply() }
            }
            step++
        }
    }
}
