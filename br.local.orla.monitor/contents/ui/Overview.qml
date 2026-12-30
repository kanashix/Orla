pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts
import QtQuick.Controls

ColumnLayout {
    id: view
    required property var readings
    readonly property var values: [readings.ram,readings.swap,readings.disk,readings.temp]
    spacing: Orla.inset
    component Copy: Text {
        color: Orla.ink
        font: Orla.fonts.body
        minimumPixelSize: 10
        fontSizeMode: Text.HorizontalFit
        maximumLineCount: 1
        elide: Text.ElideRight
    }
    component Tile: OrlaSurface {
        color: Orla.tile
        radius: Orla.cornerRadius
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.fillHeight: true
    }
    RowLayout {
        spacing: Orla.gap
        Layout.fillHeight: true
        AbstractButton {
            id: badge
            OrlaTip { mainText: badge.checked ? Ki.KI18n.i18nd("orla", "Show CPU") : Ki.KI18n.i18nd("orla", "Show GPU") }
            ButtonMotion { control: badge; duration: Orla.quick }
            checkable: true
            Accessible.checkable: true
            Accessible.description: checked ? Ki.KI18n.i18nd("orla", "Show processor") : Ki.KI18n.i18nd("orla", "Show graphics card")
            Accessible.checked: badge.checked
            readonly property color ink: checked ? Orla.inverse : Orla.ink
            Layout.preferredWidth: 38
            Layout.fillWidth: true
            Layout.horizontalStretchFactor: 38
            Layout.fillHeight: true
            readonly property var amount: checked ? view.readings.gpu : view.readings.cpu
            Accessible.name: (checked ? "GPU " : "CPU ")+view.readings.percent(amount)
            background: OrlaSurface {
                keyboardFocus: badge.visualFocus
                radius: Orla.cornerRadius
                color: Orla.action(badge.checked, badge.hovered || badge.down)
                Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
            }
            contentItem: Item {
                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        Copy { color: badge.ink; text: badge.amount==null?"—":Math.round(badge.amount); font: Orla.fonts.display }
                        Copy { color: badge.ink; visible: badge.amount!=null; text: "%"; font: Orla.fonts.title; anchors.verticalCenter: parent.verticalCenter }
                    }
                    Copy {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: badge.checked ? "GPU" : "CPU"
                        color: badge.ink
                        font: Orla.fonts.label
                    }
                }
            }
        }
        GridLayout {
            rowSpacing: 8; columnSpacing: 8; columns: 2
            Layout.fillHeight: true
            Layout.fillWidth: true
            Layout.preferredWidth: 58
            Layout.horizontalStretchFactor: 58
            Repeater {
                model: ["RAM",Ki.KI18n.i18nd("orla", "Swap"),Ki.KI18n.i18nd("orla", "Disk"),"Temp."]
                Tile {
                    id: metric
                    Accessible.role: Accessible.StaticText
                    Accessible.name: [Ki.KI18n.i18nd("orla", "Memory"), Ki.KI18n.i18nd("orla", "Swap memory"), Ki.KI18n.i18nd("orla", "Disk"), Ki.KI18n.i18nd("orla", "CPU temperature")][index] + ", " +
                                     (level == null ? Ki.KI18n.i18nd("orla", "no reading") : Math.round(level) + (index === 3 ? Ki.KI18n.i18nd("orla", " degrees Celsius") : Ki.KI18n.i18nd("orla", " percent")))
                    Accessible.description: view.readings.details[index] || ""
                    required property int index
                    required property string modelData
                    Layout.preferredHeight: 1
                    readonly property var level: view.values[index]
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 8
                        spacing: 4
                        RowLayout {
                            spacing: Orla.gap
                            Ring {
                                kind: ["ram","swap","disk","temp"][metric.index]
                                percent: metric.level
                                Layout.preferredWidth: view.width>=440 ? 40 : 32
                                Layout.preferredHeight: Layout.preferredWidth
                            }
                            Copy {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: metric.level==null?"—":Math.round(metric.level)+(metric.index===3?"°":"%")
                                font: Orla.fonts.title
                            }
                        }
                        Copy {
                            Layout.fillWidth: true
                            id: metricLabel
                            Layout.preferredHeight: Math.ceil(2*lineMetrics.height) + Orla.lineGap
                            FontMetrics { id: lineMetrics; font: metricLabel.font }
                            horizontalAlignment: Text.AlignHCenter
                            text: metric.modelData + (metric.index===3?" CPU":"\n"+view.readings.details[metric.index])
                            maximumLineCount: 2; fontSizeMode: Text.HorizontalFit
                            color: Orla.secondary; font: Orla.fonts.caption
                        }
                    }
                }
            }
        }
    }
    RowLayout {
        spacing: 8
        Layout.preferredHeight: view.width>=440 ? 76 : 64
        Layout.maximumHeight: Layout.preferredHeight
        Repeater {
            model: [Ki.KI18n.i18nd("orla", "Uptime"),Ki.KI18n.i18nd("orla", "Download"),Ki.KI18n.i18nd("orla", "Upload")]
            Tile {
                id: stat
                Accessible.role: Accessible.StaticText
                Accessible.name: modelData + ", " + view.readings.footerData[index]
                required property int index
                required property string modelData
                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width-2*Orla.gap
                    spacing: 4
                    RowLayout {
                        spacing: Orla.gap
                        Glyph { kind: ["clock","down","up"][stat.index] }
                        Copy { text: stat.modelData; Layout.fillWidth: true; color: Orla.ink; font: Orla.fonts.caption }
                    }
                    Copy { text: view.readings.footerData[stat.index]; Layout.fillWidth: true; font: Orla.fonts.label }
                }
            }
        }
    }
}
