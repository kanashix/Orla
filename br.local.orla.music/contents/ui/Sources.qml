import QtQuick
import org.kde.plasma.private.mpris as Mpris

Mpris.Mpris2Model {
    id: sources
    property Instantiator sessions: Instantiator {
        model: sources
        delegate: QtObject {
            required property var model
            readonly property var player: model.container
        }
    }
    // Plasma can retain an old currentPlayer when the multiplexer switches apps.
    readonly property var activePlayer: {
        if (currentIndex>0) return currentPlayer
        const count=sessions.count
        const preferred=sessions.objectAt(0)?.player
        if(preferred?.playbackStatus===Mpris.PlaybackStatus.Playing) return preferred
        for(let i=1;i<count;i++) {
            const player=sessions.objectAt(i)?.player
            if(player?.playbackStatus===Mpris.PlaybackStatus.Playing) return player
        }
        return preferred || currentPlayer
    }
}
