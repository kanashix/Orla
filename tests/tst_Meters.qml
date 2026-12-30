import QtQuick
import QtTest
import org.kde.ki18n as Ki
import "../br.local.orla.monitor/contents/ui" as Monitor

TestCase {
    name: "ProcessMeters"
    when: windowShown
    visible: true
    width: 448; height: 320

    Monitor.Processes {
        id: processes
        anchors.fill: parent
        active: false
        rows: [0, 1, 50, 100].map((cpu, i) => ({
            cpu, pid: i + 1, name: "Process " + i, mib: 10, allowed: false
        }))
    }

    function meters(item) {
        if (item instanceof Monitor.OrlaMeter) return [item]
        let found = []
        for (const child of item.children) found = found.concat(meters(child))
        return found
    }

    function test_processDescription() {
        tryVerify(() => meters(processes).length === 4)
        const rows = meters(processes).map(meter => meter.parent)
        verify(rows.every(row => row.Accessible.role === Accessible.ListItem))
        verify(rows.some(row => row.Accessible.name === "Process 2, PID 3, 10 MiB, CPU 50" + Ki.KI18n.i18nd("orla", " percent")))
    }

    function test_cpuFill() {
        tryVerify(() => meters(processes).length === 4)
        const bars = meters(processes).sort((a, b) => a.mapToItem(processes, 0, 0).y - b.mapToItem(processes, 0, 0).y)
        const widths = bars.map(bar => bar.children[1].width / bar.width)
        for (let i = 0; i < bars.length; ++i)
            fuzzyCompare(widths[i], processes.rows[i].cpu / 100, 0.001)
    }
}
