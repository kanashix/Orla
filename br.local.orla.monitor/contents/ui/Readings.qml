import QtQuick
import org.kde.ki18n as Ki
import org.kde.ksysguard.sensors as Sensors

Item {
    id: dataRoot
    component Reading: Sensors.Sensor {
        readonly property var number: value!=null && isFinite(value) ? Number(value) : null
    }
    Reading { id: processor; sensorId: "cpu/all/usage" }
    Reading { id: memory; sensorId: "memory/physical/usedPercent" }
    Reading { id: storage; sensorId: "disk/all/usedPercent" }
    Reading { id: thermal; sensorId: "cpu/all/averageTemperature" }
    Reading { id: graphics; sensorId: "gpu/gpu0/usage" }
    Reading { id: exchange; sensorId: "memory/swap/usedPercent" }
    Reading { id: memorySize; sensorId: "memory/physical/total" }
    Reading { id: storageSize; sensorId: "disk/all/total" }
    Reading { id: exchangeSize; sensorId: "memory/swap/total" }
    Reading { id: uptime; sensorId: "os/system/uptime" }
    Reading { id: download; sensorId: "network/all/download" }
    Reading { id: upload; sensorId: "network/all/upload" }
    readonly property var cpu: processor.number
    readonly property var ram: memory.number
    readonly property var disk: storage.number
    readonly property var gpu: graphics.number
    readonly property var swap: exchangeSize.number===0 ? 0 : exchange.number
    readonly property var temp: thermal.number>0 ? thermal.number : null
    function percent(n) { return n==null ? "—" : Math.round(n)+"%" }
    function usage(n,total) {
        if(total===0) return Ki.KI18n.i18nd("orla", "Disabled")
        if(n==null || total==null) return "—"
        const unit=total>=1099511627776 ? 1099511627776 : 1073741824
        const size=total/unit
        return (n*size/100).toLocaleString(Qt.locale(), "f", 1)+"/"+size.toLocaleString(Qt.locale(), "f", 1)+(unit===1073741824?" GiB":" TiB")
    }
    function rate(n) {
        if(n==null) return "—"
        if(n>=1048576) return (n/1048576).toLocaleString(Qt.locale(), "f", 1)+" MiB/s"
        return Math.round(n/1024)+" KiB/s"
    }
    readonly property var details: [usage(ram,memorySize.number),usage(swap,exchangeSize.number),usage(disk,storageSize.number),""]
    readonly property var footerData: [uptime.number==null?"—":Math.floor(uptime.number/3600)+" h "+Math.floor(uptime.number/60%60)+" min",rate(download.number),rate(upload.number)]
    property var history: []
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: dataRoot.history=dataRoot.history.slice(-59).concat([[dataRoot.cpu,dataRoot.ram,dataRoot.temp]])
    }
}
