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
    if playlist is HistoryPlaylist {
        return "[\(playlistName)]"
    }
        
    guard let parentPlaylist = dynamicPlaylist.basePlaylist else {
        return playlistName
    }
    let parentPlaylistName = parentPlaylist.name
        if parentPlaylistName == ALL_USER_PLAYLIST_NAME {
            return playlistName
        }
            
    return "\(playlistName) -> \(parentPlaylistName)"
}

struct PlaylistRow : View {
    @ObservedObject var playlistManager: PlaylistManager
    @ObservedObject var playlist: Playlist
    let inEditMode: Bool
    @State var playlistName: String
    @State var confirmDelete = false
    @State private var showAlert = false
    @State private var alertMessage = ""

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
            if !inEditMode || !playlistManager.canBeDeleted (playlist: playlist) {
                getImage (playlist: playlist)
                    .resizable()
                    .frame (width: buttonIconSize, height: buttonIconSize)
            } else {
                // Simulate Delete button. An Image with .onTapGesture.
                // Do not use button, since having two buttons
                // for a single list row does not work properly. See
                // https://stackoverflow.com/questions/56561064/swiftui-multiple-buttons-in-a-list-row
                Image (systemName: "minus.circle.fill")
                    .resizable ()
                    .frame (width: buttonIconSize, height: buttonIconSize)
                    .foregroundColor(.red)
                    .onTapGesture {
                        confirmDelete = true
                    }
                .confirmationDialog ("", isPresented: $confirmDelete ) {
                    Button("Delete Playlist: \(playlist.name)?") {
                        deletePlaylist (playlist: playlist)
                    }
                }
            }
            if !inEditMode || !playlist.canBeRenamed {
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
                TextField ("", text: $playlistName)
#if os (iOS)
                    .textInputAutocapitalization (.never)
#endif
                    .disableAutocorrection (true)
                    .foregroundColor (.primary)
                    .font (.body)
                Button (action: {   // Save .. name set
                    setName (playlist: playlist, newName: playlistName)
                }) {
                    Image (systemName: "square.and.arrow.down")
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
                .disabled (getSaveButtonState ())
                .alert (alertMessage, isPresented: $showAlert) {
                    Button ("OK", role: .none) { }
                }
            }
        }
    } // Body View
    
    private func setName (playlist: Playlist, newName: String) {
        do {
            try playlistManager.renamePlaylist (playlist: playlist, newName: playlistName, propagateChange: true)
        } catch {
            switch error {
            case let ErrorPlaylistRename.AlreadyExists(value):
                alertMessage = value
                showAlert = true
            default:
                alertMessage = "Rename Failed: Unknown error"
                showAlert = true
            }
        }
    }
    
    private func deletePlaylist (playlist: Playlist) {
        do {
            try playlistManager.deletePlaylist (playlist: playlist, propagateChange: true)
        } catch {
            switch error {
            default:
                alertMessage = "Delete Failed: Unknown error"
                showAlert = true
            }
        }
    }
}

#Preview {
    let playlistManager = PlaylistManager.shared ()
    let playlists = playlistManager.getPlaylists (filterText: "")
    PlaylistRow (playlistManager: playlistManager, playlist: playlists[0], inEditMode: false)
}
