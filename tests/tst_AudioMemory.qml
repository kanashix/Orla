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
            property var properties: ({})
        }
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
