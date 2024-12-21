//
//  PlaylistRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI
import Playlist

func getImage (playlist: Playlist) -> Image {
    guard let image = playlist.getImage () else { return Image ("music.note") }
    return image
}

func getPlaylistPath (playlist: Playlist) -> String {
    let playlistName = playlist.name
    
    guard let dynamicPlaylist = playlist as? DynamicPlaylist else {
        return playlistName
    }
    guard let parentPlaylist = dynamicPlaylist.basePlaylist else {
        return playlistName
    }
    let parentPlaylistName = parentPlaylist.name
    return "\(playlistName) -> \(parentPlaylistName)"
}

struct PlaylistRow : View {
    var playlist: Playlist
    var canBeRenamed: Bool
    @State var playlistName: String
    @State var dummyString: String = ""
    
    private let buttonIconSize = 30.0
    
    init (playlist: Playlist, canBeRenamed: Bool) {
        self.playlist = playlist
        self.canBeRenamed = canBeRenamed
        self.playlistName = playlist.name
    }
    
    private func getSaveButtonState () -> Bool {
        return playlistName == ""  || playlist.name == playlistName
    }

    var body: some View {
        // let _ = Self._printChanges ()
        HStack {
            getImage (playlist: playlist)
                .resizable()
                .frame (width: 30, height: 30)
            if !canBeRenamed || playlist.isReadOnly {
                Text (getPlaylistPath (playlist: playlist))
                    .foregroundColor (.primary)
                    .font (.body)
            } else {
                TextField ("", text: $playlistName)
                    .foregroundColor (.primary)
                    .font (.body)
                Button (action: {   // Save
                    playlist.setName (newName: playlistName)
                    
                    // The following workaround is simply to force a refresh.
                    dummyString = ""
                    dummyString = playlist.name
                }) {
                    Image (systemName: "square.and.arrow.down")
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
                .disabled (getSaveButtonState ())
            }
        }
    } // Body View
}

#Preview {
    let allPlaylist = getAllPlaylist ()
    let playlistManager = PlaylistManager.sharedInit (allPlaylist: allPlaylist, loadMetadataTask: loadMetadataAsTask)
    let playlists = playlistManager.getPlaylists (filterText: "")
    PlaylistRow (playlist: playlists[0], canBeRenamed: false)
}
