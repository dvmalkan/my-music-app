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

struct PlaylistRow : View {
    var playlist: Playlist
    var canBeRenamed: Bool
    @State var playlistName: String
    
    var body: some View {
        let _ = Self._printChanges ()
        HStack {
            getImage (playlist: playlist)
                .resizable()
                .frame (width: 30, height: 30)
            if !canBeRenamed || playlist.isReadOnly {
                Text (playlistName)
                    .foregroundColor (.primary)
                    .font (.body)
            } else {
                TextField ("", text: $playlistName, onEditingChanged: { (editingChanged) in
                    if !editingChanged {
                        playlist.setName (newName: playlistName)
                    }
                })
                    .foregroundColor (.primary)
                    .font (.body)
                    .onSubmit {
                        playlist.setName (newName: playlistName)
                    }
            }
        }
    } // Body View
}

#Preview {
    let allPlaylist = getAllPlaylist ()
    let playlistManager = PlaylistManager (allPlaylist: allPlaylist, loadMetadataTask: loadMetadataAsTask)
    let playlists = playlistManager.getPlaylists (filterText: "")
    PlaylistRow (playlist: playlists[0], canBeRenamed: false, playlistName: playlists[0].name)
}
