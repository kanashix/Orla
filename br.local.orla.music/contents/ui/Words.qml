pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.plasma5support as Support

Item {
    id: words
    property alias input: editor.text
    property real seconds
    property string trackKey
    property var lines: []
    property bool editing: false
    property bool failed: false
    readonly property bool loading: fetch.running || !!request
    property string status: Ki.KI18n.i18nd("orla", "Play a song to see its lyrics.")
    property string request: ""
    property int generation: 0
    function load() {
        failed=false
        generation++
        request=""
        lines=[]
        editing=false
        if (!trackKey || !JSON.parse(trackKey)[1]) {
            fetch.stop()
            status=Ki.KI18n.i18nd("orla", "Play a song to see its lyrics.")
            return
        }
        status=Ki.KI18n.i18nd("orla", "Looking for lyrics…")
        fetch.restart()
    }
    Timer {
        id: fetch
        interval: 450
        onTriggered: {
            const path=decodeURIComponent(Qt.resolvedUrl("lyrics.py").toString().replace(/^file:\/\//,""))
            const encoded=encodeURIComponent(words.trackKey).replace(/'/g,"%27")
            words.request="/usr/bin/timeout 12 /usr/bin/python3 -I '"+path.replace(/'/g,"'\\''")+"' '"+encoded+"' "+words.generation
            reader.connectSource(words.request)
        }
    }
    Support.DataSource {
        id: reader
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source)
            if(source!==words.request || words.editing) return
            words.request=""
            try {
                if(data["exit code"]!==0) throw Error("exit "+data["exit code"])
                const result=JSON.parse(data.stdout)
                if(result.state==="found" && result.text) {
                    editor.text=result.text
                    words.apply()
                    if(words.lines.length) return
                    words.editing=false
                }
                words.failed=result.state==="error"
                words.status=result.state==="instrumental" ? Ki.KI18n.i18nd("orla", "Instrumental track") :
                    result.state==="error" ? Ki.KI18n.i18nd("orla", "Could not fetch lyrics.") : Ki.KI18n.i18nd("orla", "No lyrics available for this track.")
            } catch (error) {
                console.warn("Orla Player",error)
                words.failed=true
                words.status=Ki.KI18n.i18nd("orla", "Could not load lyrics.")
            }
        }
    }
    readonly property int current: {
        if (!lines.length || lines[0].time < 0) return -1
        let a=0,b=lines.length
        while(a<b) {
            const mid=Math.floor((a+b)/2)
            if(lines[mid].time<=seconds) a=mid+1
            else b=mid
        }
        return a-1
    }
    readonly property string activeLine: current >= 0 ? lines[current].body : ""
    onTrackKeyChanged: {
        if(editor) editor.clear()
        load()
    }
    function apply() {
        fetch.stop()
        request=""
        const offset=Number(editor.text.match(/\[offset:([+-]?\d+)\]/i)?.[1] || 0)/1000
        const timed=[], plain=[]
        for(const raw of editor.text.split(/\r?\n/)) {
            const tags=raw.match(/\[\d+:\d+(?:\.\d+)?\]/g)
            const body=raw.replace(/\[[^\]]+\]/g,"").trim()
            if(!body) continue
            if(!tags) plain.push({time:-1, body:body})
            else for(const t of tags) {
                const parts=t.slice(1,-1).split(":")
                timed.push({time:60*Number(parts[0])+Number(parts[1])-offset,body:body})
            }
        }
        lines=timed.length ? timed.sort((a,b)=>a.time-b.time) : plain
        editing=!lines.length
        status=""
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: 8
        visible: words.editing
        Text { font: Orla.fonts.title; text: Ki.KI18n.i18nd("orla", "Lyrics for this track"); color: Orla.ink }
        Text { font: Orla.fonts.body; text: Ki.KI18n.i18nd("orla", "Paste lyrics or use LRC to sync. Kept until the track changes."); Layout.fillWidth: true; wrapMode: Text.Wrap; color: Orla.ink }
        ScrollView {
            id: editorView
            ScrollBar.vertical: OrlaScrollBar {
                parent: editorView
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
            }
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            Layout.fillHeight: true
            Layout.fillWidth: true
            clip: true
            TextArea {
                id: editor
                objectName: "lyricsEditor"
                Keys.onPressed: event => {
                    if (event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab) return
                    if (event.modifiers & Qt.ControlModifier) {
                        event.accepted = false
                        return
                    }
                    const back = event.key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier)
                    nextItemInFocusChain(!back).forceActiveFocus(back ? Qt.BacktabFocusReason : Qt.TabFocusReason)
                    event.accepted = true
                }
                Accessible.name: Ki.KI18n.i18nd("orla", "Lyrics for this track")
                padding: Orla.inset
                hoverEnabled: true
                selectByMouse: true
                selectionColor: Orla.accent
                selectedTextColor: Orla.inverse
                onVisibleChanged: if (!visible && activeFocus) focus = false
                palette.text: Orla.ink
                font: Orla.fonts.body
                wrapMode: TextEdit.Wrap
                color: Orla.ink
                textFormat: TextEdit.PlainText
                placeholderText: Ki.KI18n.i18nd("orla", "[00:05.00] First line")
                placeholderTextColor: Orla.secondary
                background: OrlaField { hovered: editor.hovered; keyboardFocus: editor.activeFocus }
            }
        }
        RowLayout {
            OrlaAction {
                Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: Orla.tabSize; text: Ki.KI18n.i18nd("orla", "Cancel"); onClicked: { words.editing=false; if(!words.lines.length) words.load() } }
            OrlaAction {
                Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: Orla.tabSize; text: Ki.KI18n.i18nd("orla", "Show lyrics"); enabled: /\S/.test(editor.text.replace(/\[[^\]]+\]/g,"")); onClicked: words.apply() }
        }
    }
    ColumnLayout {
        visible: !words.editing && !words.lines.length
        anchors.centerIn: parent
        width: parent.width-32
        spacing: 16
        OrlaNotice {
            Layout.fillWidth: true; fonts: Orla.fonts
            title: words.status
            kind: words.failed ? OrlaNotice.Error : words.loading ? OrlaNotice.Loading : OrlaNotice.Empty
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8
            visible: !words.loading && !!words.trackKey && !!JSON.parse(words.trackKey)[1]
            OrlaAction {
                Layout.preferredHeight: Orla.tabSize; text: Ki.KI18n.i18nd("orla", "Try again"); onClicked: words.load() }
            OrlaAction {
                Layout.preferredHeight: Orla.tabSize; text: Ki.KI18n.i18nd("orla", "Enter lyrics"); onClicked: { words.editing=true; editor.forceActiveFocus() } }
        }
    }
    OrlaSurface {
        z: 1; anchors.fill: list
        visible: list.visible && list.activeFocus && !list.timed
        keyboardFocus: true; color: "transparent"; radius: Orla.cornerRadius
    }
    ListView {
        id: list
        visible: !words.editing && words.lines.length>0
        anchors.fill: parent
        clip: true
        spacing: 16
        model: words.lines
        readonly property bool timed: count > 0 && words.lines[0]?.time >= 0
        readonly property int verse: timed ? Math.max(0,words.current) : -1
        property int previous: -1
        interactive: !timed
        activeFocusOnTab: !timed && contentHeight > height
        Accessible.role: Accessible.List
        Accessible.name: Ki.KI18n.i18nd("orla", "Song lyrics")
        keyNavigationEnabled: false
        Keys.onUpPressed: contentY = Math.max(originY, contentY - 48)
        Keys.onDownPressed: contentY = Math.min(originY + Math.max(0, contentHeight - height), contentY + 48)
        Keys.onPressed: event => {
            if (event.modifiers !== Qt.NoModifier) return
            if (event.key === Qt.Key_Home) positionViewAtBeginning()
            else if (event.key === Qt.Key_End) positionViewAtEnd()
            else return
            event.accepted = true
        }
        ScrollBar.vertical: OrlaScrollBar {
            id: verseBar
            policy: list.timed ? ScrollBar.AlwaysOff : ScrollBar.AsNeeded
        }
        currentIndex: -1
        topMargin: timed ? height/2 : 0
        bottomMargin: topMargin
        cacheBuffer: Math.ceil(height)
        NumberAnimation {
            id: scroll
            target: list
            property: "contentY"
            duration: Math.round(Orla.duration * 1.6)
            easing.type: Easing.InOutCubic
        }
        function resetPosition() {
            scroll.stop()
            previous = -1
            Qt.callLater(centerLine)
        }
        function centerLine() {
            if (!visible || !count || height <= 0) return
            forceLayout()
            if (!timed) {
                positionViewAtBeginning()
                return
            }
            scroll.stop()
            const adjacent = previous >= 0 && Math.abs(verse-previous) === 1
            if (!itemAtIndex(verse)) positionViewAtIndex(verse,ListView.Center)
            const line = itemAtIndex(verse)
            if (!line) return
            const targetY = line.y + (line.height-height)/2
            previous = verse
            if (adjacent && scroll.duration > 0) {
                scroll.from = contentY
                scroll.to = targetY
                scroll.start()
            } else contentY = targetY
        }
        onVerseChanged: Qt.callLater(centerLine)
        onModelChanged: resetPosition()
        onVisibleChanged: resetPosition()
        onHeightChanged: resetPosition()
        onWidthChanged: resetPosition()
        delegate: Text {
            required property int index
            required property var modelData
            readonly property bool active: index === words.current
            width: (list.width - verseBar.gutter) / 1.06
            transformOrigin: Item.Left
            scale: active ? 1.06 : 1
            Behavior on scale { NumberAnimation { duration: Orla.duration; easing.type: Easing.OutCubic } }
            Accessible.role: Accessible.ListItem
            Accessible.name: text
            Accessible.selected: active
            text: modelData.body
            textFormat: Text.PlainText
            color: Orla.ink
            opacity: !list.timed || active ? 1 : Math.max(.36,.86-Math.abs(index-list.verse)*.16)
            font: Orla.fonts.title
            Behavior on opacity { NumberAnimation { duration: Orla.duration; easing.type: Easing.OutCubic } }
            wrapMode: Text.Wrap
        }
    }
}
