import QtQuick
import QtTest
import "../br.local.orla.music/contents/ui" as Music

TestCase {
    name: "OrlaStreamOutputs"
    when: windowShown
    visible: true
    width: 400; height: 200
    QtObject { id: first; property int deviceIndex: 56 }
    QtObject { id: second; property int deviceIndex: 56 }
    ListModel {
        id: devices
        function label(sink) { return sink.name }
    }
    SignalSpy { id: confirmed; target: a; signalName: "confirmed" }
    Music.StreamOutputs {
        id: a
        width: parent.width
        stream: first; application: "A"; outputs: devices
    }
    Music.StreamOutputs {
        id: b
        y: 64; width: parent.width
        stream: second; application: "B"; outputs: devices
    }
    function button(group, name) {
        return group.children.find(child => child.text === name)
    }
    function test_selectByDeviceIndex() {
        devices.append({PulseObject: {index: 56, name: "Soundbar", default: true}})
        devices.append({PulseObject: {index: 92, name: "Headset", default: false}})
        const headset = button(a, "Headset")
        headset.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Space)
        compare(confirmed.count, 1)
        compare(confirmed.signalArguments[0][0], "Headset")
        compare(first.deviceIndex, 92)
        compare(second.deviceIndex, 56)
        verify(headset.checked)
        verify(button(b, "Soundbar").checked)
        verify(devices.get(0).PulseObject.default)
        verify(!devices.get(1).PulseObject.default)
        devices.move(1, 0, 1)
        verify(button(a, "Headset").checked)
        first.deviceIndex = 56
        compare(confirmed.count, 1)
        verify(button(a, "Soundbar").checked)
        button(a, "Soundbar").click()
        compare(confirmed.signalArguments[1][0], "Soundbar")
        devices.clear()
        tryVerify(() => !button(a, "Headset"))
    }
}
