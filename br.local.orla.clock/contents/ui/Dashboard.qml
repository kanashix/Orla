pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "style"

ColumnLayout {
    id: root
    property alias sectionBar: tabs
    Keys.onPressed: event => tabs.handle(event)
    required property TimeTools tools
    required property date now
    readonly property string clockFormat: Qt.locale().timeFormat(Locale.LongFormat).replace(/\s*\(?t+\)?/, "").trim()
    required property string dateText
    readonly property var cfg: tools.settings
    spacing: Orla.inset
    component Caption: Text {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        font: Orla.fonts.body
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 11
        color: Orla.secondary
    }
    component Readout: Caption {
        Accessible.role: Accessible.StaticText
        Accessible.name: text
        font: Orla.fonts.display
        color: Orla.ink
        minimumPixelSize: 22
    }
    RowLayout {
        Accessible.role: Accessible.PageTabList
        Accessible.name: Ki.KI18n.i18nd("orla", "Clock")
        Accessible.description: Ki.KI18n.i18nd("orla", "Ctrl+Tab to switch sections. Tab to reach controls.")
        spacing: Orla.gap
        OrlaSections {
            id: tabs
            current: root.tools.page
            model: [Ki.KI18n.i18nd("orla", "Clock"),Ki.KI18n.i18nd("orla", "Alarm"),Ki.KI18n.i18nd("orla", "Stopwatch"),Ki.KI18n.i18nd("orla", "Timer")]
            Pill {
                activeFocusOnTab: activeFocus || index === tabs.current
                required property int index
                required property string modelData
                text: modelData
                font: Orla.fonts.tab
                symbol: ["clock","notifications","chronometer","timer"][index]
                emphasis: root.tools.page === index
                Accessible.role: Accessible.PageTab
                Accessible.onPressAction: if (enabled && visible) {
                    if (!Accessible.selected) click()
                    forceActiveFocus(Qt.TabFocusReason)
                }
                Accessible.selectable: true
                Accessible.selected: emphasis
                showText: emphasis
                padding: 0
                property real expansion: emphasis ? 1 : 0
                Behavior on expansion { NumberAnimation { duration: Orla.duration; easing.type: Easing.OutCubic } }
                Layout.fillWidth: false
                Layout.minimumWidth: 0
                Layout.preferredWidth: Orla.tabWidth(root.width, 4, expansion)
                Layout.preferredHeight: Orla.tabSize
                onClicked: root.tools.page = index
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 8
                    width: 6; height: 6; radius: 3
                    color: Orla.ink
                    visible: !parent.emphasis && [false,root.tools.armed,root.tools.timing,root.tools.counting][parent.index]
                }
            }
        }
    }
    property string confirmation: ""
    onVisibleChanged: if (!visible) confirmation = ""
    Connections {
        target: root.tools
        function onPageChanged() { root.confirmation = "" }
    }
    ColumnLayout {
        visible: !!root.confirmation
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Orla.inset
        Keys.onEscapePressed: { root.confirmation = ""; tabs.focusCurrent() }
        Item { Layout.fillHeight: true }
        OrlaNotice {
            Layout.fillWidth: true; fonts: Orla.fonts; kind: OrlaNotice.Warning
            title: root.confirmation === "watch" ? Ki.KI18n.i18nd("orla", "Reset the stopwatch?") : Ki.KI18n.i18nd("orla", "Cancel the timer?")
            detail: root.confirmation === "watch" ? Ki.KI18n.i18nd("orla", "The recorded time and laps will be deleted.")
                                                  : Ki.KI18n.i18nd("orla", "The remaining time will be discarded.")
        }
        RowLayout {
            spacing: Orla.gap
            Pill {
                Layout.preferredWidth: 1
                id: keep
                KeyNavigation.tab: accept
                KeyNavigation.backtab: accept
                text: Ki.KI18n.i18nd("orla", "Keep")
                onVisibleChanged: if (visible) forceActiveFocus(Qt.TabFocusReason)
                onClicked: root.confirmation = ""
            }
            Pill {
                Layout.preferredWidth: 1
                id: accept
                text: root.confirmation === "watch" ? Ki.KI18n.i18nd("orla", "Reset") : Ki.KI18n.i18nd("orla", "Cancel")
                emphasis: true
                onClicked: {
                    if (root.confirmation === "watch" && !root.tools.timing) root.tools.split()
                    else if (root.confirmation === "timer" && countdown.active) root.tools.resetTimer()
                    root.confirmation = ""
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
    Pages {
        visible: !root.confirmation
        Layout.fillHeight: true
        Layout.fillWidth: true
        currentIndex: root.tools.page
        ColumnLayout {
            spacing: 8
            Item {
                Layout.fillHeight: true
                Layout.fillWidth: true
                Dial {
                    anchors.centerIn: parent
                    width: Math.min(parent.width,parent.height)
                    height: width
                    now: root.now
                }
            }
            Readout { text: root.now.toLocaleTimeString(Qt.locale(), root.clockFormat); Accessible.name: Ki.KI18n.i18nd("orla", "Current time, ") + text + ", " + root.dateText }
            Caption { text: root.dateText }
        }
        ColumnLayout {
            spacing: height < 360 ? Orla.gap : Orla.inset
            Item { Layout.fillHeight: true }
            Picker {
                Layout.fillWidth: true
                alarm: true
                visible: !root.tools.armed
                value: root.cfg.alarmMinutes
                onEdited: total => root.cfg.alarmMinutes = total
            }
            Readout {
                visible: root.tools.armed
                Accessible.name: Ki.KI18n.i18nd("orla", "Alarm at ") + text + ", " + new Date(root.cfg.alarmAt).toLocaleDateString(Qt.locale(), Locale.LongFormat)
                text: new Date(root.cfg.alarmAt).toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
            }
            Caption {
                visible: root.tools.armed
                text: Ki.KI18n.i18nd("orla", "Next alarm · ") + new Date(root.cfg.alarmAt).toLocaleDateString(Qt.locale(),Locale.LongFormat)
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                spacing: 8
                Repeater {
                    model: [Ki.KI18n.i18nd("orla", "Once"),Ki.KI18n.i18nd("orla", "Every day")]
                    Pill {
                        required property int index
                        required property string modelData
                        text: modelData
                        choiceMode: true
                        emphasis: root.cfg.daily === (index === 1)
                        Accessible.selected: emphasis
                        onClicked: root.cfg.daily = index === 1
                    }
                }
            }
            Pill {
                text: Ki.KI18n.i18nd("orla", "Alarm")
                toggleMode: true
                emphasis: root.tools.armed
                Accessible.description: root.tools.armed ? Ki.KI18n.i18nd("orla", "Disable alarm") : Ki.KI18n.i18nd("orla", "Enable alarm")
                onClicked: root.tools.arm()
            }
        }
        ColumnLayout {
            spacing: Orla.inset
            Item { Layout.fillHeight: true; visible: !root.tools.laps.length }
            Readout {
                text: root.tools.duration(root.tools.elapsed,true)
                Accessible.name: Ki.KI18n.i18nd("orla", "Stopwatch ") + (root.tools.timing ? Ki.KI18n.i18nd("orla", "running, ") + root.tools.duration(root.tools.elapsed,false) : Ki.KI18n.i18nd("orla", "stopped, ") + text)
            }
            OrlaNotice {
                Layout.fillWidth: true; visible: !root.tools.laps.length
                fonts: Orla.fonts; kind: OrlaNotice.Empty
                title: Ki.KI18n.i18nd("orla", "No laps recorded")
                detail: root.tools.timing ? Ki.KI18n.i18nd("orla", "Press Lap to record a time.") : ""
            }
            Item { Layout.fillHeight: true; visible: !root.tools.laps.length }
            ListView {
                id: history
                activeFocusOnTab: count > 0
                keyNavigationEnabled: true
                Accessible.role: Accessible.List
                Accessible.name: Ki.KI18n.i18nd("orla", "Stopwatch laps")
                Keys.onPressed: event => {
                    if (event.modifiers !== Qt.NoModifier) return
                    if (event.key === Qt.Key_Home) currentIndex = 0
                    else if (event.key === Qt.Key_End) currentIndex = count - 1
                    else return
                    event.accepted = true
                }
                Layout.fillHeight: true
                Layout.fillWidth: true
                visible: count > 0
                clip: true
                spacing: Orla.gap
                model: root.tools.laps
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: OrlaScrollBar { id: historyBar }
                delegate: OrlaListRow {
                    id: lap
                    Accessible.role: Accessible.ListItem
                    Accessible.name: Ki.KI18n.i18nd("orla", "Lap ") + (history.count - index) + ", " + root.tools.duration(modelData - (root.tools.laps[index + 1] || 0), true)
                    viewport: history
                    keyboardFocus: history.activeFocus && ListView.isCurrentItem
                    required property int index
                    required property real modelData
                    width: history.width - historyBar.gutter
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Orla.inset; anchors.rightMargin: Orla.inset
                        spacing: Orla.gap
                        Caption {
                            text: Ki.KI18n.i18nd("orla", "Lap ") + (history.count - lap.index)
                            font: Orla.fonts.label; color: lap.foreground
                            horizontalAlignment: Text.AlignLeft
                        }
                        Caption {
                            text: root.tools.duration(lap.modelData - (root.tools.laps[lap.index + 1] || 0), true)
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }
            }
            RowLayout {
                spacing: 8
                Pill {
                    text: root.tools.timing ? Ki.KI18n.i18nd("orla", "Lap") : Ki.KI18n.i18nd("orla", "Reset")
                    enabled: root.tools.timing || root.tools.elapsed > 0
                    onClicked: if (root.tools.timing) root.tools.split(); else root.confirmation = "watch"
                }
                Pill {
                    text: root.tools.timing ? Ki.KI18n.i18nd("orla", "Pause") : root.tools.elapsed > 0 ? Ki.KI18n.i18nd("orla", "Resume") : Ki.KI18n.i18nd("orla", "Start")
                    emphasis: true
                    onClicked: root.tools.toggleWatch()
                }
            }
        }
        ColumnLayout {
            id: countdown
            readonly property bool active: root.tools.counting || root.tools.paused
            onActiveChanged: if (!active && root.confirmation === "timer") root.confirmation = ""
            spacing: height < 360 ? Orla.gap : Orla.inset
            Item { Layout.fillHeight: true }
            Picker {
                Layout.fillWidth: true
                visible: !countdown.active
                alarm: false
                value: root.cfg.timerSeconds
                onEdited: total => root.cfg.timerSeconds = total
            }
            Readout {
                visible: countdown.active
                text: root.tools.duration(root.tools.remaining*1000,false)
                Accessible.name: Ki.KI18n.i18nd("orla", "Time remaining, ") + text + (root.tools.paused ? Ki.KI18n.i18nd("orla", ", paused") : Ki.KI18n.i18nd("orla", ", running"))
            }
            OrlaMeter {
                visible: countdown.active
                Layout.fillWidth: true
                fraction: root.tools.remaining / Math.max(1, root.cfg.timerSeconds)
                Behavior on fraction { NumberAnimation { duration: Orla.quick } }
            }
            Caption {
                visible: countdown.active
                text: root.tools.paused ? Ki.KI18n.i18nd("orla", "Paused") : Ki.KI18n.i18nd("orla", "Ends at ") + new Date(root.cfg.timerEnd).toLocaleTimeString(Qt.locale(), root.clockFormat)
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                visible: !countdown.active
                spacing: 8
                Repeater {
                    model: [1,5,10,25]
                    Pill {
                        required property int modelData
                        text: modelData + " min"
                        choiceMode: true
                        emphasis: root.cfg.timerSeconds === modelData*60
                        onClicked: root.cfg.timerSeconds = modelData*60
                    }
                }
            }
            RowLayout {
                spacing: 8
                Pill {
                    visible: countdown.active
                    text: Ki.KI18n.i18nd("orla", "Cancel")
                    onClicked: root.confirmation = "timer"
                }
                Pill {
                    enabled: root.cfg.timerSeconds > 0
                    text: root.tools.counting ? Ki.KI18n.i18nd("orla", "Pause") : root.tools.paused ? Ki.KI18n.i18nd("orla", "Resume") : Ki.KI18n.i18nd("orla", "Start")
                    emphasis: true
                    onClicked: root.tools.toggleTimer()
                }
            }
        }
    }
}
