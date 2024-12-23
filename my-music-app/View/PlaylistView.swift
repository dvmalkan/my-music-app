//
//  ContentView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI
import Playlist

struct PlaylistView: View {
    @ObservedObject var playlistManager: PlaylistManager
    @Binding var basePlaylist: Playlist?

    @State private var inSavePlaylist = false
    @FocusState private var newPlaylistFocused: Bool
    @State private var playlistName: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var inRenameMode: Bool = false
    
    private let buttonIconSize = 30.0

    var body: some View {
        
        VStack {
            NavigationStack {
                HStack {
                    Spacer ()
                    TextField ("", text:$playlistManager.filterText, prompt: Text("Find"))
                        .onReceive (
                            // This is the equivalent of onChange on the filterText.
                            // The difference is that we wait for 2 seconds, before reacting to filterText
                            // change. Thus listeners to the Notification below get a delayed message.
                            // Note that this makes no difference to the Playlist List rebuilding.
                            // It rebuilds everytime filterText is changed in the TextField. This is
                            // because the PlaylistView reacts to any change to playlistManager.
                        playlistManager.$filterText.debounce (for: .seconds(2), scheduler: DispatchQueue.main)) { _ in
                            NotificationCenter.default.post (name: .playlistFilterTextChange, object: playlistManager.filterText)
                        }
                        .padding ()
                        .textInputAutocapitalization (.never)
                        .disableAutocorrection (true)
                        .overlay(
                            RoundedRectangle (cornerRadius: 10)
                                .stroke (Color.cyan, lineWidth: 2)
                        )
                    Spacer ()
                } // HStack
                HStack {
                    Button (action: {   // New Playlist button
                        inSavePlaylist = true
                        newPlaylistFocused = true
                    }) {
                        StaticPlaylist.getImage ()
                            .resizable()
                            .frame (width: 40, height: 40)
                        Text ("New Playlist")
                    }
                    .padding (.leading)
                    Spacer ()
                    Toggle (inRenameMode ? "Done" : "Edit", isOn: $inRenameMode)
                        .toggleStyle (.button)
                        .padding (.trailing)
                } // HStack
                HStack {
                    if inSavePlaylist {
                        Spacer ()
                        TextField ("", text:$playlistName, prompt: Text("New playlist name"))
                            .padding ()
                            .textInputAutocapitalization (.never)
                            .disableAutocorrection (true)
                            .overlay(
                                RoundedRectangle (cornerRadius: 10)
                                    .stroke (Color.cyan, lineWidth: 2)
                            )
                            .onSubmit {
                                createStaticPlaylist ()
                            }
                            .focused($newPlaylistFocused)
                        Button (action: {   // Save
                            createStaticPlaylist ()
                        }) {
                            Image (systemName: "square.and.arrow.down")
                                .resizable ()
                                .frame (width: buttonIconSize, height: buttonIconSize)
                        }
                        .padding (.trailing)
                        .alert (alertMessage, isPresented: $showAlert) {
                            Button ("OK", role: .cancel) { }
                        }
                        Button (action: {       // Cancel
                            inSavePlaylist = false
                            newPlaylistFocused = false
                        }) {
                            Image (systemName: "xmark")
                                .resizable ()
                                .frame (width: buttonIconSize - 10, height: buttonIconSize - 10)
                        }
                        .padding (.trailing)
                    }
                } // HStack
                List (selection: $playlistManager.selectedId) {
                    ForEach (playlistManager.getPlaylists (filterText: playlistManager.filterText)) { playlist in
                        PlaylistRow (playlist: playlist, canBeRenamed: inRenameMode)
                            .deleteDisabled (playlist.isReadOnly)
                    }
                    .onDelete (perform: removeRows)
                    .listStyle (.plain)
                    .onChange (of: playlistManager.selectedId) {
                        guard let selectedId = playlistManager.selectedId else { return }
                        // Set basePlaylist - this change is caught by ContentView to switch to PlayablesView
                        basePlaylist = playlistManager.getPlaylist (id: selectedId)
                    }
                } // List
            } // NavigationStack
        } // VStack
    } // Body: View
    
    private func removeRows (indexset: IndexSet) {
        for index in indexset {
            let playlist = playlistManager.getPlaylist (selectionId: index)
            
            if playlist != nil {
                playlistManager.removePlaylist (playlist: playlist!)
            }
        }
        
    }
    
    private func createStaticPlaylist () {
        do {
            let playlist = try playlistManager.createStaticPlaylist (name: playlistName)
            playlistName = ""
            inSavePlaylist = false
            newPlaylistFocused = false
            print ("Static Playlist: \(playlist) created")
        } catch {
            switch error {
            case let ErrorPlaylistCreate.AlreadyExists(value):
                alertMessage = value
                showAlert = true
            default:
                print ("Unknown error")
            }
        }
    }
} // PlaylistView

public extension Notification.Name {
    static let playlistFilterTextChange = Notification.Name ("playlistFilterTextChange")
}

#Preview {
    @Previewable @State var basePlaylist: Playlist?
    let playlistManager = PlaylistManager.shared ()
    PlaylistView (playlistManager: playlistManager, basePlaylist: $basePlaylist)
}
