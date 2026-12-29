import QtQuick
import QtQuick.Controls.Basic
import QtTest
import "../br.local.orla.clock/contents/ui" as Clock

TestCase {
    name: "ButtonFeedback"
    when: windowShown
    visible: true
    width: 440; height: 120
    Button {
        id: button
        x: 16; y: 16; width: 400; height: 48
        text: "Orla"
        hoverEnabled: true
        Clock.ButtonMotion { id: feedback; control: button; duration: 100 }
    }
    SignalSpy { id: clicks; target: button; signalName: "clicked" }
    function init() {
        mouseMove(button, -8, -8)
        button.enabled = true
        feedback.duration = 100
        clicks.clear()
        tryCompare(button.background, "scale", 1)
    }
    function test_pointer() {
        mouseMove(button, 1, 24)
        tryVerify(() => button.background.scale > 1)
        verify(button.background.scale <= 1.0051)
        mousePress(button, 1, 24)
        tryVerify(() => button.contentItem.scale < 1)
        compare(button.width, 400)
        mouseRelease(button, 1, 24)
        compare(clicks.count, 1)
        tryVerify(() => button.background.scale > 1)
        mouseMove(button, -8, -8)
        tryCompare(button.background, "scale", 1)
    }
    function test_keyboard() {
        button.forceActiveFocus()
        keyPress(Qt.Key_Space)
        tryVerify(() => button.contentItem.scale < 1)
        keyRelease(Qt.Key_Space)
        tryCompare(button.contentItem, "scale", 1)
        compare(clicks.count, 1)
    }
    function test_disabled() {
        button.enabled = false
        mouseMove(button, 20, 20)
        mouseClick(button, 20, 20)
        compare(clicks.count, 0)
        compare(button.background.scale, 1)
    }
    Component {
        id: choice
        Clock.Pill { x: 16; y: 68; width: 192; height: 48; choiceMode: true; emphasis: true; text: "Hoje" }
    }
    function test_selectedChoiceSurvivesActivation() {
        const item = createTemporaryObject(choice, this)
        verify(item.checked && item.Accessible.checked)
        item.click()
        verify(item.checked && item.Accessible.checked)
        item.emphasis = false
        verify(!item.checked && !item.Accessible.checked)
        item.emphasis = true
        verify(item.checked && item.Accessible.checked)
    }
    function test_focusAndSelection() {
        const item = createTemporaryObject(choice, this)
        verify(!!item)
        item.forceActiveFocus(Qt.TabFocusReason)
        tryCompare(item.background, "focused", true)
        verify(item.Accessible.checked)
        item.enabled = false
        tryCompare(item.background, "focused", false)
        verify(item.Accessible.checked)
        verify(item.opacity < 1 && item.opacity > 0)
        item.enabled = true
        compare(item.opacity, 1)
        button.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Tab)
        tryCompare(item.background, "focused", true)
        item.emphasis = false
        verify(!item.Accessible.checked)
        verify(item.background.focused)
    }
    function test_reducedMotion() {
        feedback.duration = 0
        mouseMove(button, 20, 20)
        mousePress(button, 20, 20)
        compare(button.background.scale, 1)
        mouseRelease(button, 20, 20)
        compare(clicks.count, 1)
    }
}
