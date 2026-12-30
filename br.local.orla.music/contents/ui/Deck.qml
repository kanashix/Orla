import QtQuick
import QtCore
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.private.volume as Volume

Item {
    id: root
    property alias sectionBar: tabs
    Keys.onPressed: event => tabs.handle(event)
    required property var sources
    readonly property var p: sources.activePlayer
    readonly property bool playing: p?.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property real position: Math.max(0,(p?.position ?? 0)/1000000)
    property int page: 0
    property alias lyrics: words
    Settings {
        id: aliases
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/Orla/audio.ini"
    }
    Volume.PulseObjectFilterModel {
        id: devices
        sourceModel: Volume.SinkModel {}
        filterOutInactiveDevices: true
        function label(sink) {
            return sink?.name ? aliases.value(sink.name, "") || sink.description || sink.name : ""
        }
    }
    Timer { interval: 200; running: root.visible && root.Window.window?.visible === true && root.playing && !seek.pressed; repeat: true; onTriggered: root.p?.updatePosition() }
    Connections {
        target: root.Window.window
        function onVisibleChanged() { if (root.Window.window?.visible) root.p?.updatePosition() }
    }
    function stamp(t) { return Math.floor(t/60)+":"+String(Math.floor(t%60)).padStart(2,"0") }
    component LabelText: Text {
        Layout.fillWidth: true
        textFormat: Text.PlainText
        font: Orla.fonts.body
        color: Orla.ink
        elide: Text.ElideRight
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: Orla.inset
        RowLayout {
            Layout.fillWidth: true
            spacing: Orla.gap
            Accessible.role: Accessible.PageTabList
            Accessible.name: Ki.KI18n.i18nd("orla", "Music")
            Accessible.description: Ki.KI18n.i18nd("orla", "Ctrl+Tab to switch sections. Tab to reach controls.")
            OrlaSections {
                id: tabs
                current: root.page
                model: [Ki.KI18n.i18nd("orla", "Player"),Ki.KI18n.i18nd("orla", "Lyrics"),Ki.KI18n.i18nd("orla", "Apps"),Ki.KI18n.i18nd("orla", "Sources"),Ki.KI18n.i18nd("orla", "Audio output")]
                Key {
                    activeFocusOnTab: activeFocus || active
                    required property int index
                    required property string modelData
                    text: modelData
                    glyph: ["wave","lyrics","mix","bars","volume"][index]
                    active: root.page===index
                    caption: active
                    padding: 0
                    property real expansion: active ? 1 : 0
                    Behavior on expansion { NumberAnimation { duration: Orla.duration; easing.type: Easing.OutCubic } }
                    Layout.preferredWidth: Orla.tabWidth(root.width, tabs.count, expansion)
                    Layout.minimumWidth: 0
                    Layout.preferredHeight: Orla.tabSize
                    onClicked: root.page=index
                    Accessible.role: Accessible.PageTab
                    Accessible.onPressAction: if (enabled && visible) {
                        if (!Accessible.selected) click()
                        forceActiveFocus(Qt.TabFocusReason)
                    }
                    Accessible.selectable: true
                    Accessible.selected: active
                }
            }
        }
        Pages {
            currentIndex: root.page === 0 && !root.p ? tabs.count : root.page
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                spacing: Orla.inset
                RowLayout {
                    Layout.fillHeight: true
                    Layout.maximumHeight: 256
                    Layout.fillWidth: true
                    spacing: 16
                    Cover {
                        Layout.preferredWidth: Math.min(root.width*.38,root.height*.41)
                        Layout.preferredHeight: Math.min(root.width*.38,root.height*.41)

                        playing: root.playing
                        url: root.p?.artUrl || ""
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Accessible.role: Accessible.StaticText
                        Accessible.name: [root.p?.track || Ki.KI18n.i18nd("orla", "Untitled"), root.p?.artist, root.p?.album,
                                          root.p?.identity, root.playing ? Ki.KI18n.i18nd("orla", "Playing") : Ki.KI18n.i18nd("orla", "Paused")].filter(Boolean).join(", ")
                        OrlaSurface {
                            implicitHeight: 28
                            implicitWidth: Math.min(root.width*.49,sourceName.implicitWidth+48)
                            radius: Orla.cornerRadius; color: Orla.tile
                            Bars { anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter; playing: root.playing }
                            Text {
                                id: sourceName
                                anchors.left: parent.left; anchors.leftMargin: 32
                                anchors.right: parent.right; anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.p?.identity || Ki.KI18n.i18nd("orla", "Player"); color: Orla.ink; font: Orla.fonts.caption; elide: Text.ElideRight; textFormat: Text.PlainText
                            }
                        }
                        LabelText { text: root.p?.track || (root.p ? Ki.KI18n.i18nd("orla", "Untitled") : Ki.KI18n.i18nd("orla", "Nothing playing")); font: Orla.fonts.title; maximumLineCount: 2; wrapMode: Text.Wrap }
                        LabelText { text: root.p?.artist || (root.p ? (root.playing ? Ki.KI18n.i18nd("orla", "Playing") : Ki.KI18n.i18nd("orla", "Paused")) : Ki.KI18n.i18nd("orla", "Start playback")); color: Orla.secondary; font: Orla.fonts.label }
                        LabelText { text: root.p?.album || ""; visible: !!text; color: Orla.secondary; font: Orla.fonts.caption }
                    }
                }
                LabelText { visible: !!text; text: words.activeLine; font: Orla.fonts.title; horizontalAlignment: Text.AlignHCenter }
                RowLayout {
                    spacing: 8
                    Text { font: Orla.fonts.caption; text: root.stamp(seek.pressed ? seek.value : root.position); color: Orla.ink }
                Slider {
                    id: seek
                    objectName: "OrlaPlayback"
                    function seekBy(seconds) {
                        if (!enabled || !visible || !root.p) return
                        root.p.position = Math.round(Math.max(from, Math.min(to, value + seconds)) * 1000000)
                    }
                    Accessible.onIncreaseAction: seekBy(5)
                    Accessible.onDecreaseAction: seekBy(-5)
                    OrlaTip {
                        id: positionTip
                        mainText: root.stamp(seek.position * seek.to) + " / " + root.stamp(seek.to)
                        hideOnClick: false
                    }
                    padding: 0
                    Layout.fillWidth: true
                    implicitHeight: 32
                    Accessible.name: Ki.KI18n.i18nd("orla", "Playback position")
                    Accessible.description: root.p?.length > 0 ? root.stamp(value) + Ki.KI18n.i18nd("orla", " of ") + root.stamp(to) : Ki.KI18n.i18nd("orla", "Duration unavailable")
                    from: 0
                    to: (root.p?.length > 0) ? Math.max(1, root.p.length/1000000) : 1
                    value: root.position
                    enabled: !!root.p?.canSeek && !!(root.p?.length > 0)
                    live: true
                    onMoved: if (root.p && !pressed) root.p.position = Math.round(value*1000000)
                    onPressedChanged: {
                        if (pressed) positionTip.showToolTip()
                        else {
                            positionTip.hideImmediately()
                            if (enabled) root.p.position = Math.round(value*1000000)
                        }
                    }
                    horizontalPadding: Orla.gap
                    hoverEnabled: true
                    background: OrlaMeter {
                        control: seek
                        x: seek.leftPadding; width: seek.availableWidth
                        height: implicitHeight
                        y: (seek.height - height) / 2
                    }
                    handle: null
                }

                    Text { font: Orla.fonts.caption; text: root.p?.length > 0 ? root.stamp(seek.to) : "—"; color: Orla.ink }
                }
                RowLayout {
                    spacing: 8
                    component Transport: Key {
                        Layout.preferredWidth: Math.min(root.width*.15,64)
                        Layout.preferredHeight: Math.min(root.width*.15,64)
                    }
                    Transport {
                        glyph: "shuffle"; text: Ki.KI18n.i18nd("orla", "Shuffle")
                        Accessible.role: Accessible.Switch
                        checked: active
                        Accessible.checkable: true
                        Accessible.checked: active
                        active: root.p?.shuffle === Mpris.ShuffleStatus.On
                        enabled: !!root.p && root.p.shuffle !== Mpris.ShuffleStatus.Unknown
                        onClicked: root.p.shuffle=active ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On
                    }
                    Transport { glyph: "previous"; text: Ki.KI18n.i18nd("orla", "Previous"); enabled: !!root.p?.canGoPrevious; onClicked: root.p.Previous() }
                    Transport {
                        Layout.fillWidth: true
                        active: true; glyph: root.playing ? "pause" : "play"
                        text: root.playing ? Ki.KI18n.i18nd("orla", "Pause") : Ki.KI18n.i18nd("orla", "Play")
                        enabled: root.playing ? !!root.p?.canPause : !!root.p?.canPlay
                        onClicked: root.p.PlayPause()
                    }
                    Transport { glyph: "next"; text: Ki.KI18n.i18nd("orla", "Next"); enabled: !!root.p?.canGoNext; onClicked: root.p.Next() }
                    Transport {
                        Accessible.checkable: true
                        checked: active
                        Accessible.checked: checked
                        glyph: root.p?.loopStatus === Mpris.LoopStatus.Track ? "once" : "repeat"
                        text: !active ? Ki.KI18n.i18nd("orla", "Repeat off") : glyph === "once" ? Ki.KI18n.i18nd("orla", "Repeat track") : Ki.KI18n.i18nd("orla", "Repeat playlist")
                        active: enabled && root.p.loopStatus !== Mpris.LoopStatus.None
                        enabled: !!root.p && root.p.loopStatus !== Mpris.LoopStatus.Unknown
                        onClicked: root.p.loopStatus = !active ? Mpris.LoopStatus.Playlist : glyph==="once" ? Mpris.LoopStatus.None : Mpris.LoopStatus.Track
                    }
                }
            }
            Words { id: words; seconds: root.position; trackKey: JSON.stringify([root.p?.identity || "",root.p?.track || "",root.p?.artist || "",root.p?.album || "",Math.round((root.p?.length || 0)/1000000)]) }
            Mixer { outputs: devices }
            Choices {
                model: root.sources
                onPicked: index => { root.sources.currentIndex=index; root.page=0 }
            }
            Choices {
                objectName: "audioOutputs"
                outputs: true
                model: devices
                outputLabel: devices.label
            }
            component Choices: ListView {
                id: players
                property bool outputs: false
                property var outputLabel
                signal picked(int index)
                Timer {
                    id: confirmation
                    property string requested
                    interval: 2000
                    onTriggered: {
                        if (requested && requested !== Volume.Server.defaultSink?.name) {
                            failure.restart()
                        }
                    }
                }
                Timer { id: failure; interval: 3500 }
                Connections {
                    target: Volume.Server
                    function onDefaultSinkChanged() {
                        if (Volume.Server.defaultSink?.name === confirmation.requested) confirmation.stop()
                    }
                }
                Accessible.role: Accessible.List
                Accessible.name: outputs ? Ki.KI18n.i18nd("orla", "Audio output") : Ki.KI18n.i18nd("orla", "Available players")
                boundsBehavior: Flickable.StopAtBounds
                readonly property real rowWidth: width - sourceBar.gutter
                ScrollBar.vertical: OrlaScrollBar { id: sourceBar }
                clip: true
                displayMarginBeginning: Math.max(0, contentHeight)
                displayMarginEnd: displayMarginBeginning
                spacing: Orla.gap
                delegate: Button {
                    id: playerChoice
                    onVisualFocusChanged: if (visualFocus) playerChoice.ListView.view.positionViewAtIndex(index, ListView.Contain)
                    OrlaTip { mainText: playerChoice.text }
                    ButtonMotion { control: playerChoice; duration: Orla.quick }
                    required property int index
                    required property var model
                    width: players.rowWidth
                    height: background.implicitHeight
                    padding: 0
                    readonly property var sink: players.outputs ? model.PulseObject : null
                    readonly property bool pending: !!sink && confirmation.running && confirmation.requested === sink.name && !chosen
                    Accessible.name: text
                    Accessible.description: stateLabel.text
                    text: players.outputs ? players.outputLabel(sink)
                        : index===0 ? Ki.KI18n.i18nd("orla", "Automatic") : model.display || model.identity || Ki.KI18n.i18nd("orla", "Player ") + (index+1)
                    readonly property bool chosen: players.outputs ? !!sink && Volume.Server.defaultSink === sink : players.model.currentIndex === index
                    Accessible.role: Accessible.RadioButton
                    Accessible.checkable: true
                    checked: chosen
                    Accessible.checked: checked
                    contentItem: Item {
                        LabelText {
                            anchors.left: parent.left; anchors.leftMargin: Orla.inset
                            anchors.right: stateLabel.left; anchors.rightMargin: Orla.gap
                            anchors.verticalCenter: parent.verticalCenter
                            text: playerChoice.text; font: Orla.fonts.label
                            wrapMode: Text.Wrap
                            maximumLineCount: players.outputs && parent.height >= 2 * Math.max(1, font.pixelSize) + Orla.inset ? 2 : 1
                            color: sourceRow.foreground
                        }
                        LabelText {
                            id: stateLabel
                            anchors.right: mark.left; anchors.rightMargin: Orla.gap
                            anchors.verticalCenter: parent.verticalCenter
                            text: playerChoice.pending ? Ki.KI18n.i18nd("orla", "Switching…")
                                : playerChoice.chosen ? Ki.KI18n.i18nd("orla", "In use") : ""
                            font: Orla.fonts.caption; color: sourceRow.secondary
                        }
                        OrlaCheck {
                            id: mark
                            anchors.right: parent.right; anchors.rightMargin: Orla.inset
                            anchors.verticalCenter: parent.verticalCenter
                            chosen: playerChoice.chosen
                            ink: Orla.ink; inverse: Orla.inverse; duration: Orla.quick
                        }
                    }
                    background: OrlaListRow {
                        id: sourceRow
                        viewport: playerChoice.ListView.view
                        keyboardFocus: playerChoice.visualFocus
                        chosen: playerChoice.chosen
                        highlighted: playerChoice.hovered || playerChoice.down
                    }
                    onClicked: {
                        if (!players.outputs) players.picked(index)
                        else if (sink) {
                            failure.stop()
                            if (chosen && !confirmation.running) return
                            confirmation.requested = sink.name
                            confirmation.restart()
                            sink.default = true
                        }
                    }
                }
                OrlaNotice {
                    anchors.centerIn: parent; width: parent.width; fonts: Orla.fonts
                    kind: OrlaNotice.Empty; visible: players.count===0
                    title: players.outputs ? Ki.KI18n.i18nd("orla", "No audio outputs available") : Ki.KI18n.i18nd("orla", "No players available")
                }
                header: OrlaNotice {
                    width: players.rowWidth
                    height: visible ? implicitHeight : 0
                    visible: failure.running && players.count > 0
                    fonts: Orla.fonts; kind: OrlaNotice.Error
                    title: Ki.KI18n.i18nd("orla", "Could not switch audio output")
                    onVisibleChanged: if (visible) players.positionViewAtBeginning()
                }
            }
            Item {
                OrlaNotice {
                    anchors.centerIn: parent; width: parent.width
                    fonts: Orla.fonts; kind: OrlaNotice.Empty
                    title: Ki.KI18n.i18nd("orla", "Nothing playing")
                    detail: Ki.KI18n.i18nd("orla", "Play music or a video to control playback.")
                }
            }
        }
    }
}
