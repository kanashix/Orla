import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts
import QtQuick.Controls

ColumnLayout {
    id: dashboard
    property alias sectionBar: tabs
    Keys.onPressed: event => tabs.handle(event)
    required property var readings
    property int page: 0
    spacing: Orla.inset
    RowLayout {
        Accessible.role: Accessible.PageTabList
        Accessible.name: Ki.KI18n.i18nd("orla", "System monitor")
        Accessible.description: Ki.KI18n.i18nd("orla", "Ctrl+Tab to switch sections. Tab to reach controls.")
        spacing: Orla.gap
        OrlaSections {
            id: tabs
            current: dashboard.page
            model: [Ki.KI18n.i18nd("orla", "Now"),Ki.KI18n.i18nd("orla", "Charts"),Ki.KI18n.i18nd("orla", "Processes")]
            Button {
                activeFocusOnTab: activeFocus || selected
                id: tab
                OrlaTip { mainText: tab.text }
                ButtonMotion { control: tab; duration: Orla.quick }
                required property int index
                required property string modelData
                readonly property bool selected: dashboard.page===index
                readonly property color ink: selected ? Orla.inverse : Orla.ink
                padding: 0
                property real expansion: selected ? 1 : 0
                Behavior on expansion { NumberAnimation { duration: Orla.duration; easing.type: Easing.OutCubic } }
                Layout.preferredWidth: Orla.tabWidth(dashboard.width, 3, expansion)
                Layout.minimumWidth: 0
                Layout.preferredHeight: Orla.tabSize
                text: modelData
                Accessible.name: text
                Accessible.role: Accessible.PageTab
                Accessible.onPressAction: if (enabled && visible) {
                    if (!Accessible.selected) click()
                    forceActiveFocus(Qt.TabFocusReason)
                }
                Accessible.selectable: true
                Accessible.selected: selected
                onClicked: dashboard.page=index
                background: OrlaSurface {
                    radius: Orla.cornerRadius
                    color: Orla.action(tab.selected, tab.hovered || tab.down)
                    Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
                    keyboardFocus: tab.visualFocus
                }
                contentItem: Item {
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
                        Glyph { anchors.verticalCenter: parent.verticalCenter; kind: ["now","graph","list"][tab.index]; ink: tab.ink }
                        Text { anchors.verticalCenter: parent.verticalCenter; visible: tab.selected && tab.width > implicitWidth + 48; text: tab.text; color: tab.ink; font: Orla.fonts.tab }
                    }
                }
            }
        }
    }
    readonly property bool noData: readings.cpu == null && readings.ram == null && readings.temp == null
        && (page === 1 || (readings.disk == null && readings.gpu == null && readings.swap == null))
    Timer { id: firstRead; running: dashboard.visible && dashboard.noData && dashboard.page < 2; interval: 5000 }
    Pages {
        currentIndex: dashboard.page < 2 && dashboard.noData ? 3 : dashboard.page
        Layout.fillWidth: true
        Layout.fillHeight: true
        Item { Overview { anchors.fill: parent; readings: dashboard.readings } }
        Charts { readings: dashboard.readings }
        Processes { active: dashboard.visible && dashboard.page===2 }
        Item {
            OrlaNotice {
                anchors.centerIn: parent; width: parent.width; fonts: Orla.fonts
                kind: firstRead.running ? OrlaNotice.Loading : OrlaNotice.Empty
                title: firstRead.running ? Ki.KI18n.i18nd("orla", "Reading sensors…") : Ki.KI18n.i18nd("orla", "No readings available")
            }
        }
    }
}
