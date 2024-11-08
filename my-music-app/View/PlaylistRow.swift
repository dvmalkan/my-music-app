//
//  PlaylistRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI
import Playlist

struct PlaylistRow : View {
    var playlist: Playlist
    var canBeRenamed: Bool
    @State var playlistName: String
    
    private func getImage () -> Image {
        guard let image = playlist.getImage () else { return Image ("music.note") }
        return image
    }
    
    var body: some View {
        HStack {
            getImage ()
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
    }
}

#Preview {
    let allPlaylist = getAllPlaylist ()
    let playlistManager = PlaylistManager (allPlaylist: allPlaylist, loadMetadataTask: loadMetadataAsTask)
    let playlists = playlistManager.getPlaylists (filterText: "")
    PlaylistRow (playlist: playlists[0], canBeRenamed: false, playlistName: playlists[0].name)
}
