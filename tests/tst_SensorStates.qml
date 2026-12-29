import QtQuick
import QtTest
import "../br.local.orla.monitor/contents/ui" as Monitor

TestCase {
    name: "SensorStates"
    when: windowShown
    visible: true
    width: 448; height: 424

    Monitor.Dashboard {
        id: board
        anchors.fill: parent
        readings: QtObject {
            property var cpu: null
            property var ram: null
            property var temp: null
            property var disk: null
            property var gpu: null
            property var swap: null
            property var history: []
            property var details: ["", "", "", ""]
            property var footerData: ["", "", ""]
            function percent(n) { return n == null ? "—" : n + "%" }
        }
    }
    function visibleNotice(item) {
        if (!item.visible) return null
        if (item instanceof Monitor.OrlaNotice) return item
        for (const child of item.children) {
            const notice = visibleNotice(child)
            if (notice) return notice
        }
        return null
    }
    function test_lateReading() {
        const notice = visibleNotice(board)
        verify(!!notice)
        compare(notice.kind, Monitor.OrlaNotice.Loading)
        tryCompare(notice, "kind", Monitor.OrlaNotice.Empty, 6500)
        board.readings.cpu = 0
        verify(!board.noData)
        tryCompare(notice, "visible", false)
        compare(visibleNotice(board), null)
    }
}
