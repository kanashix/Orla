import QtQuick
import QtTest
import "../br.local.orla.music/contents/ui" as Music

TestCase {
    name: "OrlaAudioOutputs"
    visible: true
    when: windowShown
    width: 472; height: 408
    Music.Sources { id: sources }
    Music.Deck { id: deck; anchors.fill: parent; sources: sources }
    ListModel { id: devices }
    function test_switchOutput() {
        const outputs = findChild(deck, "audioOutputs")
        verify(outputs)
        outputs.model = devices
        deck.sectionBar.focusCurrent()
        keyClick(Qt.Key_5, Qt.ControlModifier)
        tryCompare(outputs, "visible", true)
        compare(outputs.count, 0)
        devices.append({PulseObject: {name: "test-hdmi", description: "HDMI", default: false}})
        tryVerify(() => outputs.itemAtIndex(0) !== null)
        const row = outputs.itemAtIndex(0)
        compare(row.text, "HDMI")
        row.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Space)
        compare(row.sink.default, true)
        tryCompare(row, "pending", true, 500)
        verify(row.Accessible.description.length > 0)
        devices.clear()
        tryCompare(outputs, "count", 0)
        keyClick(Qt.Key_1, Qt.ControlModifier)
        tryCompare(deck, "page", 0)
    }
}
