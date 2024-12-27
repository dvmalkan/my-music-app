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
    @State private var inEditMode: Bool = false
    
    private let buttonIconSize = 30.0

    var body: some View {
        
        VStack {
            NavigationStack {
                HStack {
                    Spacer ()
                    TextField ("", text:$playlistManager.filterText, prompt: Text("Find"))
                    /*
                        .onReceive (playlistManager.$filterText
                            .debounce (for: .seconds(5), scheduler: DispatchQueue.main) ) {_ in
                                UIApplication.shared.endEditing () // Hides the keyboard
                            }
                     */
                        .padding ()
                        .textInputAutocapitalization (.never)
                        .disableAutocorrection (true)
                        .border (.blue, width: 1)
                        .clipShape (RoundedRectangle (cornerRadius: 12))
                    /*
                        .overlay (
                            RoundedRectangle (cornerRadius: 10)
                                .stroke (Color.cyan, lineWidth: 2))
                     */
                        .onChange (of: playlistManager.filterText) {
                            NotificationCenter.default.post (name: .playlistFilterTextChange, object: playlistManager.filterText)
                        }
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
                    Toggle (inEditMode ? "Done" : "Edit", isOn: $inEditMode)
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
                        PlaylistRow (playlistManager: playlistManager, playlist: playlist, inEditMode: inEditMode)
                            .deleteDisabled (playlist.isReadOnly)
                    }
                    .onDelete (perform: removeRows)
                    .listStyle (.plain)
                    .onChange (of: playlistManager.selectedId) {
                        guard let selectedId = playlistManager.selectedId else {
                            basePlaylist = nil
                            return
                        }
                        // Set basePlaylist - this change is caught by ContentView to switch to PlayablesView
                        basePlaylist = playlistManager.getPlaylist (id: selectedId)
                    }
                } // List
            } // NavigationStack
        } // VStack
        .onAppear () {
            playlistManager.selectedId = nil
            inEditMode = false
        }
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
            let playlist = try playlistManager.createStaticPlaylist (name: playlistName, description: "")
            playlistName = ""
            inSavePlaylist = false
            newPlaylistFocused = false
            print ("Static Playlist: \(playlist) created")
        } catch {
            switch error {
            case let ErrorPlaylistCreate.NullName(value):
                alertMessage = value
                showAlert = true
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
