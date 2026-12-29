import QtQuick
import QtTest
import "../br.local.orla.monitor/contents/ui" as Monitor

TestCase {
    name: "OrlaChoices"
    when: windowShown
    visible: true
    width: 456; height: 340

    Monitor.Overview {
        id: overview
        anchors.fill: parent
        readings: ({
            cpu: 20, gpu: 35, ram: 40, swap: 0, disk: 60, temp: 55,
            details: ["", "", ""], footerData: ["", "", ""],
            percent: amount => amount + "%"
        })
    }

    function test_sensorUnits() {
        const labels = []
        function visit(item) {
            if (item.Accessible.role === Accessible.StaticText) labels.push(item.Accessible.name)
            for (const child of item.children) visit(child)
        }
        visit(overview)
        verify(labels.includes("Temperatura da CPU, 55 graus Celsius"))
        verify(labels.includes("Memória RAM, 40 por cento"))
        verify(labels.includes("Memória de troca, 0 por cento"))
    }
    function test_accessibleToggle() {
        const badge = overview.childAt(48, 64).childAt(48, 64)
        compare(badge.Accessible.name, "CPU 20%")
        compare(badge.Accessible.checked, false)
        mouseClick(badge)
        compare(badge.Accessible.name, "GPU 35%")
        compare(badge.Accessible.checked, true)
        badge.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(badge.Accessible.name, "CPU 20%")
        compare(badge.Accessible.checked, false)
    }
}
