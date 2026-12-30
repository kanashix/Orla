import QtQuick
import QtTest
import org.kde.ki18n as Ki
import "../br.local.orla.clock/contents/ui" as Clock
import "../br.local.orla.music/contents/ui" as Music

TestCase {
    name: "OrlaFields"
    when: windowShown
    visible: true
    width: 424; height: 344

    Clock.Picker {
        id: picker
        width: parent.width; height: 200
        alarm: false; value: 0
        onEdited: total => value = total
    }
    Music.Words {
        id: words
        anchors.fill: parent
        visible: editing
    }
    function field(index) {
        const part = picker.children.find(child => child.index === index)
        return part.children.find(child => child instanceof TextInput)
    }
    function init() {
        words.editing = false
        picker.value = 0
        picker.alarm = false
        picker.forceActiveFocus()
        wait(30)
    }
    function test_timer() {
        const hours = field(0), minutes = field(1), seconds = field(2)
        mouseClick(hours)
        keyClick(Qt.Key_2)
        keyClick(Qt.Key_3)
        compare(hours.text, "23")
        compare(picker.value, 23 * 3600)
        mouseClick(minutes)
        keyClick(Qt.Key_5)
        keyClick(Qt.Key_9)
        mouseClick(seconds)
        keyClick(Qt.Key_5)
        keyClick(Qt.Key_9)
        compare(picker.value, 86399)
        keyClick(Qt.Key_Up)
        compare(seconds.text, "00")
        keyClick(Qt.Key_Down)
        compare(seconds.text, "59")
        picker.value = 600
        compare(minutes.text, "10")
        compare(seconds.text, "00")
    }
    function test_alarm() {
        picker.alarm = true
        wait(30)
        const hours = field(0), minutes = field(1)
        mouseClick(hours)
        keyClick(Qt.Key_2)
        keyClick(Qt.Key_4)
        verify(hours.text !== "24")
        keyClick(Qt.Key_A)
        compare(hours.text, "2")
        keyClick(Qt.Key_Return)
        compare(hours.text, "02")
        mouseClick(minutes)
        keyClick(Qt.Key_6)
        keyClick(Qt.Key_0)
        verify(minutes.text !== "60")
        picker.forceActiveFocus()
        compare(minutes.text, "06")
        compare(picker.value, 126)
    }
    function test_hiddenFieldReleasesFocus() {
        const hours = field(0)
        mouseClick(hours)
        verify(hours.activeFocus)
        picker.visible = false
        try {
            verify(!hours.activeFocus)
            keyClick(Qt.Key_3)
            compare(picker.value, 0)
        } finally {
            picker.visible = true
        }
    }
    function test_clearTrackDuringLookup() {
        words.trackKey = JSON.stringify(["Player", "Track"])
        verify(words.loading)
        words.trackKey = JSON.stringify(["Player", ""])
        verify(!words.loading)
        compare(words.status, Ki.KI18n.i18nd("orla", "Play a song to see its lyrics."))
        wait(500)
        compare(words.request, "")
        verify(!words.failed)
    }
    function test_editor() {
        words.editing = true
        words.input = "[00:01.00]Linha A\n[00:05.00]Linha B"
        words.apply()
        compare(words.lines.length, 2)
        compare(words.lines[1].time, 5)
        compare(words.editing, false)
    }
}
