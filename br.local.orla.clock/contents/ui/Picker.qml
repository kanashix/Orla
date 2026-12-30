pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import QtQuick.Layouts
import QtQuick.Controls.Basic as Controls
import "style"

RowLayout {
    id: picker
    required property bool alarm
    required property int value
    signal edited(int total)
    FontMetrics { id: digitMetrics; font: Orla.fonts.display }
    spacing: Orla.gap
    Repeater {
        model: picker.alarm ? 2 : 3
        ColumnLayout {
            id: part
            required property int index
            readonly property string title: [Ki.KI18n.i18nd("orla", "Hours"),Ki.KI18n.i18nd("orla", "Minutes"),Ki.KI18n.i18nd("orla", "Seconds")][index]
            readonly property int unit: [3600,60,1][index] / (picker.alarm ? 60 : 1)
            readonly property int limit: index === 0 ? 24 : 60
            readonly property int number: Math.floor(picker.value/unit)%limit
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            spacing: Orla.lineGap
            function setNumber(n) {
                if (n !== number) picker.edited(picker.value + (n - number) * unit)
            }
            function adjust(step) {
                setNumber((number + step + limit) % limit)
            }
            Pill {
                text: Ki.KI18n.i18nd("orla", "Increase ") + part.title.toLowerCase()
                Accessible.description: (picker.alarm ? Ki.KI18n.i18nd("orla", "Alarm") : Ki.KI18n.i18nd("orla", "Timer")) + Ki.KI18n.i18nd("orla", ", current value ") + part.number
                showText: false
                symbol: "plus"
                autoRepeat: true
                Layout.preferredHeight: 40
                onClicked: part.adjust(1)
            }
            Controls.TextField {
                id: digits
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: Math.max(56, Math.ceil(digitMetrics.height) + 2 * Orla.lineGap)
                Accessible.name: part.title
                Accessible.description: (picker.alarm ? Ki.KI18n.i18nd("orla", "Alarm") : Ki.KI18n.i18nd("orla", "Timer")) + Ki.KI18n.i18nd("orla", ", from 0 to ") + (part.limit - 1) + Ki.KI18n.i18nd("orla", ". Use the arrow keys to adjust.")
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                padding: Orla.lineGap
                leftPadding: Orla.gap; rightPadding: Orla.gap
                font: Orla.fonts.display
                color: Orla.ink
                palette.text: Orla.ink
                selectionColor: Orla.accent
                selectedTextColor: Orla.inverse
                onVisibleChanged: if (!visible && activeFocus) focus = false
                hoverEnabled: true
                selectByMouse: true
                inputMethodHints: Qt.ImhDigitsOnly
                maximumLength: 2
                validator: RegularExpressionValidator {
                    regularExpression: part.index === 0 ? /[01]?[0-9]|2[0-3]/ : /[0-5]?[0-9]/
                }
                readonly property string formatted: String(part.number).padStart(2, "0")
                Component.onCompleted: text = formatted
                onFormattedChanged: if (!activeFocus || Number(text) !== part.number) text = formatted
                onTextEdited: if (acceptableInput) part.setNumber(Number(text))
                onActiveFocusChanged: {
                    if (activeFocus) selectAll()
                    else text = formatted
                }
                onReleased: if (!selectedText) selectAll()
                onAccepted: { text = formatted; selectAll() }
                Keys.onUpPressed: { part.adjust(1); selectAll() }
                Keys.onDownPressed: { part.adjust(-1); selectAll() }
                background: OrlaField { hovered: digits.hovered; keyboardFocus: digits.activeFocus }
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: part.title
                font: Orla.fonts.caption
                color: Orla.secondary
            }
            Pill {
                text: Ki.KI18n.i18nd("orla", "Decrease ") + part.title.toLowerCase()
                Accessible.description: (picker.alarm ? Ki.KI18n.i18nd("orla", "Alarm") : Ki.KI18n.i18nd("orla", "Timer")) + Ki.KI18n.i18nd("orla", ", current value ") + part.number
                showText: false
                symbol: "minus"
                autoRepeat: true
                Layout.preferredHeight: 40
                onClicked: part.adjust(-1)
            }
        }
    }
}
