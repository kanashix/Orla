pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.plasma5support as Support

Item {
    id: root
    required property bool active
    property var rows: []
    property var pending: null
    property bool loaded: false
    property bool refreshing: false
    property bool stopping: false
    property bool holding: false
    property string notice: ""
    readonly property string path: decodeURIComponent(Qt.resolvedUrl("processes.py").toString().replace(/^file:\/\//,""))
    readonly property string command: "/usr/bin/timeout 4 /usr/bin/python3 -I '" + path.replace(/'/g,"'\\''") + "'"
    function refresh() {
        if(!active || refreshing || pending || stopping || holding || list.activeFocus || list.moving) return
        refreshing=true
        runner.connectSource(command)
    }
    function confirm() {
        if(!pending || stopping || !/^[0-9]+$/.test(pending.pid) || !/^[0-9]+$/.test(pending.start)) return
        stopping=true
        runner.connectSource(command+" "+pending.pid+" "+pending.start)
    }
    property bool successful: false
    function notify(message, success = false) {
        successful=success
        notice=message
        hideNotice.restart()
    }
    Timer { id: hideNotice; interval: 4500; onTriggered: root.notice="" }
    onActiveChanged: if(!active && !stopping) pending=null
    Timer { interval: 2500; running: root.active; triggeredOnStart: true; repeat: true; onTriggered: root.refresh() }
    Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source)
            const reading=source===root.command
            try {
                if(data["exit code"]!==0) throw Error("exit "+data["exit code"])
                const result=JSON.parse(data.stdout)
                if(reading) {
                    if(!Array.isArray(result.rows)) throw Error("Expected process list")
                    if(!root.pending && !root.holding && !list.activeFocus && !list.moving) {
                        const offset=list.contentY-list.originY
                        root.rows=result.rows
                        root.loaded=true
                        list.forceLayout()
                        list.contentY=list.originY+Math.max(0,Math.min(offset,list.contentHeight-list.height))
                    }
                }
                if(result.message) root.notify(Ki.KI18n.i18nd("orla", result.message), result.ok === true)
            } catch(error) {
                console.warn("Orla",error)
                root.notify(reading?Ki.KI18n.i18nd("orla", "Could not refresh processes."):Ki.KI18n.i18nd("orla", "Could not request termination."))
            } finally {
                if(reading) root.refreshing=false
                else {root.stopping=false;root.pending=null;Qt.callLater(root.refresh)}
            }
        }
    }
    component LabelText: Text {
        color: Orla.ink
        textFormat: Text.PlainText
        font: Orla.fonts.body
        elide: Text.ElideRight
    }
    TextMetrics { id: memorySize; font: Orla.fonts.caption; text: "999.9 GiB" }
    TextMetrics { id: cpuSize; font: Orla.fonts.label; text: "99.9%" }
    ColumnLayout {
        anchors.fill: parent
        visible: !root.pending
        spacing: 8
        OrlaNotice {
            Layout.fillWidth: true; visible: !!root.notice; fonts: Orla.fonts
            title: root.notice; kind: root.successful ? OrlaNotice.Success : OrlaNotice.Error
        }
        ListView {
            id: list
            Accessible.role: Accessible.List
            Accessible.name: Ki.KI18n.i18nd("orla", "Running processes")
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true; spacing: Orla.gap
            boundsBehavior: Flickable.StopAtBounds
            model: root.rows
            ScrollBar.vertical: OrlaScrollBar { id: scrollBar }
            OrlaNotice {
                anchors.centerIn: parent; width: list.width; fonts: Orla.fonts
                visible: !list.count && !root.notice
                kind: !root.loaded && root.refreshing ? OrlaNotice.Loading : OrlaNotice.Empty
                title: kind === OrlaNotice.Loading ? Ki.KI18n.i18nd("orla", "Reading processes…") : Ki.KI18n.i18nd("orla", "No processes available")
            }
            delegate: OrlaListRow {
                id: entry
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.name + ", PID " + modelData.pid + ", " + Math.round(modelData.mib) + " MiB, CPU " + modelData.cpu + Ki.KI18n.i18nd("orla", " percent")
                required property int index
                viewport: list
                required property var modelData
                width: list.width - scrollBar.gutter
                highlighted: endButton.enabled && (endButton.hovered || endButton.down)
                OrlaMeter {
                    x: Orla.inset
                    width: Math.max(0, endButton.x - Orla.gap)
                    anchors.bottom: parent.bottom; anchors.bottomMargin: Orla.gap
                    fraction: entry.modelData.cpu / 100
                }
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: Orla.inset; anchors.rightMargin: Orla.gap
                    spacing: 8
                    LabelText {
                        Layout.bottomMargin: Orla.inset
                        Layout.fillWidth: true; text: entry.modelData.name; font: Orla.fonts.label
                        OrlaTip { mainText: parent.text; subText: "PID " + entry.modelData.pid }
                    }
                    LabelText {
                        Layout.bottomMargin: Orla.inset
                        Layout.preferredWidth: Math.ceil(memorySize.advanceWidth); horizontalAlignment: Text.AlignRight
                        fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11
                        text: entry.modelData.mib>=1024 ? (entry.modelData.mib/1024).toLocaleString(Qt.locale(), "f", 1)+" GiB" : Math.round(entry.modelData.mib)+" MiB"
                        font: Orla.fonts.caption; color: Orla.secondary
                    }
                    LabelText { Layout.bottomMargin: Orla.inset; Layout.preferredWidth: Math.ceil(cpuSize.advanceWidth); horizontalAlignment: Text.AlignRight; text: entry.modelData.cpu+"%"; font: Orla.fonts.label }
                    AbstractButton {
                        id: endButton
                        onVisualFocusChanged: if (visualFocus) list.positionViewAtIndex(entry.index, ListView.Contain)
                        OrlaTip { mainText: endButton.Accessible.name }
                        ButtonMotion { control: endButton; duration: Orla.quick }
                        Layout.preferredWidth: 40; Layout.preferredHeight: 40
                        enabled: entry.modelData.allowed
                        opacity: enabled ? 1 : Orla.disabledOpacity
                        Accessible.description: Math.round(entry.modelData.mib) + " MiB, CPU " + entry.modelData.cpu + Ki.KI18n.i18nd("orla", " percent. ")
                            + (enabled ? Ki.KI18n.i18nd("orla", "Asks for confirmation before ending") : Ki.KI18n.i18nd("orla", "Cannot end this process"))
                        Accessible.name: Ki.KI18n.i18nd("orla", "End ")+entry.modelData.name+" PID "+entry.modelData.pid
                        background: OrlaSurface { keyboardFocus: endButton.visualFocus; radius: Orla.cornerRadius; color: endButton.enabled && (endButton.hovered || endButton.down) ? Orla.danger : "transparent"; Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } } }
                        contentItem: Item { Glyph { anchors.centerIn: parent; kind: "close" } }
                        onPressedChanged: root.holding=pressed
                        onClicked: root.pending=entry.modelData
                    }
                }
            }
        }
    }
    ColumnLayout {
        anchors.centerIn: parent; width: parent.width-32
        visible: !!root.pending
        spacing: 16
        Keys.onEscapePressed: if (!root.stopping) root.pending = null
        OrlaNotice {
            Layout.fillWidth: true; fonts: Orla.fonts; kind: root.stopping ? OrlaNotice.Loading : OrlaNotice.Warning
            title: root.stopping ? Ki.KI18n.i18nd("orla", "Requesting termination…") : Ki.KI18n.i18nd("orla", "End %1?", root.pending?.name ?? "")
            detail: "PID "+(root.pending?.pid ?? "")+Ki.KI18n.i18nd("orla", " · Unsaved changes may be lost.")
        }
        RowLayout {
            spacing: 8
            OrlaAction {
                KeyNavigation.tab: accept
                KeyNavigation.backtab: accept
                Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: Orla.tabSize; text: Ki.KI18n.i18nd("orla", "Cancel"); onVisibleChanged: if (visible) forceActiveFocus(Qt.TabFocusReason); enabled: !root.stopping; onClicked: root.pending=null }
            OrlaAction {
                id: accept
                Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: Orla.tabSize; emphasis: true; text: root.stopping ? Ki.KI18n.i18nd("orla", "Requesting…") : Ki.KI18n.i18nd("orla", "End"); enabled: !root.stopping; onClicked: root.confirm() }
        }
    }
}
