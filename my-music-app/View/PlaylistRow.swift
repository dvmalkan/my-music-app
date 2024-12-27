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
    let playlistManager: PlaylistManager
    let playlist: Playlist
    let inEditMode: Bool
    @State var playlistName: String
    @State var dummyString: String = ""
    
    private let buttonIconSize = 30.0
    
    init (playlistManager: PlaylistManager, playlist: Playlist, inEditMode: Bool) {
        self.playlistManager = playlistManager
        self.playlist = playlist
        self.inEditMode = inEditMode
        self.playlistName = playlist.name
    }
    
    private func getSaveButtonState () -> Bool {
        return playlistName == ""  || playlist.name == playlistName
    }

    var body: some View {
        // let _ = Self._printChanges ()
        HStack {
            if !inEditMode || playlist.isReadOnly {
                getImage (playlist: playlist)
                    .resizable()
                    .frame (width: buttonIconSize, height: buttonIconSize)
                VStack (alignment: .leading) {
                    Text (getPlaylistPath (playlist: playlist))
                        .foregroundColor (.primary)
                        .font (.body)
                    if playlist.description != "" {
                        Text (playlist.description)
                            .foregroundColor (.secondary)
                            .font (Font.custom ("OpenSans-Bold", size: 15))
                    }
                }
            } else {
                Button (action: {   // Delete
                    playlistManager.removePlaylist (playlist: playlist)
                }) {
                    Image (systemName: "minus.circle.fill")
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                        .foregroundColor(.red)
                }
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
    let playlistManager = PlaylistManager.shared ()
    let playlists = playlistManager.getPlaylists (filterText: "")
    PlaylistRow (playlistManager: playlistManager, playlist: playlists[0], inEditMode: false)
}
