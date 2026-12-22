// Pega o que está tocando pelo MPRIS (Spotify, navegador, Elisa...).
import QtQuick
import org.kde.plasma.private.mpris as Mpris

QtObject {
    property var modelo: Mpris.Mpris2Model { }
    readonly property var p: modelo.currentPlayer
    readonly property bool temPlayer: !!p
    readonly property bool tocando: !!p && p.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string titulo: p ? (p.track || "") : ""
    readonly property string artista: p ? (p.artist || p.identity || "") : ""
    readonly property url capa: p ? (p.artUrl || "") : ""
    function anterior() { if (p) p.Previous() }
    function alternar() { if (p) p.PlayPause() }
    function proxima() { if (p) p.Next() }
}
