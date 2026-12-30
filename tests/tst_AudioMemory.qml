import QtQuick
import QtCore
import QtTest
import "../br.local.orla.music/contents/ui" as Music

TestCase {
    id: test
    name: "OrlaAudioMemory"
    readonly property url file: StandardPaths.writableLocation(StandardPaths.TempLocation)
        + "/orla-audio-test-" + Date.now() + "-" + Math.random() + ".ini"
    ListModel { id: devices; dynamicRoles: true }
    ListModel { id: inputs; dynamicRoles: true }
    Component {
        id: controller
        Music.AudioMemory { streams: inputs; outputs: devices; location: test.file }
    }
    Component {
        id: stream
        QtObject {
            property int deviceIndex: 12
            property int volume: 65536
            property bool volumeWritable: true
            property bool muted: false
            property var properties: ({})
        }
    }
    function test_independentMute() {
        const a = createTemporaryObject(stream, test, {properties: {"application.id": "test.a"}})
        const b = createTemporaryObject(stream, test, {properties: {"application.id": "test.b"}})
        const old = controller.createObject(test)
        old.rememberMute(a, true)
        old.rememberMute(b, true)
        old.rememberMute(b, false)
        old.destroy()
        wait(0)
        a.volumeWritable = false
        a.volume = 24248
        b.volume = 0
        b.muted = true
        inputs.append({PulseObject: a})
        const memory = createTemporaryObject(controller, test)
        tryCompare(a, "muted", true)
        inputs.append({PulseObject: b})
        tryCompare(b, "muted", false)
        a.muted = false
        b.muted = true
        tryCompare(a, "muted", true, 1000)
        tryCompare(b, "muted", false, 1000)
        compare(a.volume, 24248)
        compare(b.volume, 0)
        compare(a.deviceIndex, 12)
        inputs.clear()
    }
    function test_independentVolumes() {
        const first = createTemporaryObject(stream, test, {properties: {"application.name": "A"}})
        const second = createTemporaryObject(stream, test, {properties: {"application.name": "B"}})
        const old = controller.createObject(test)
        old.rememberVolume(first, 24248)
        old.rememberVolume(second, 0)
        old.destroy()
        wait(0)
        first.muted = true
        second.volumeWritable = false
        inputs.append({PulseObject: first})
        const memory = createTemporaryObject(controller, test)
        tryCompare(first, "volume", 24248)
        verify(first.muted)
        inputs.append({PulseObject: second})
        compare(second.volume, 65536)
        second.volumeWritable = true
        tryCompare(second, "volume", 0)
        verify(!second.muted)
        second.volume = 10486
        tryCompare(second, "volume", 0, 1000)
        first.volume = 12345
        devices.append({PulseObject: {name: "soundbar", index: 14}})
        compare(first.volume, 12345)
        const unknown = createTemporaryObject(stream, test, {properties: {"application.name": "C"}})
        inputs.append({PulseObject: unknown})
        compare(unknown.volume, 65536)
        inputs.clear()
        devices.clear()
    }
    function test_restartAndReconnect() {
        const old = controller.createObject(test)
        const original = createTemporaryObject(stream, test, { properties: {
            "application.id": "test.player", "application.name": "Music"
        }})
        old.remember(original, "headset")
        old.destroy()
        wait(0)
        const player = createTemporaryObject(stream, test, { properties: {
            "application.id": "test.player", "application.name": "Música"
        }})
        const other = createTemporaryObject(stream, test, { properties: {
            "application.id": "test.other", "application.name": "Música"
        }})
        devices.append({PulseObject: {name: "soundbar", index: 12}})
        inputs.append({PulseObject: player})
        inputs.append({PulseObject: other})
        const memory = createTemporaryObject(controller, test)
        compare(player.deviceIndex, 12)
        devices.append({PulseObject: {name: "headset", index: 85}})
        tryCompare(player, "deviceIndex", 85)
        compare(other.deviceIndex, 12)
        devices.remove(1)
        player.deviceIndex = 12
        devices.append({PulseObject: {name: "headset", index: 103}})
        tryCompare(player, "deviceIndex", 103)
        memory.remember(player, "soundbar")
        inputs.clear()
        inputs.append({PulseObject: player})
        tryCompare(player, "deviceIndex", 12)
        inputs.clear()
        devices.clear()
    }
}
