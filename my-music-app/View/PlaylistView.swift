//
//  PlaylistView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI
import Playlist

struct PlaylistView: View {
    let appContext: AppContext
    @ObservedObject var playlistManager: PlaylistManager
    @Binding var basePlaylist: Playlist?

    @State private var inSavePlaylist = false
    @FocusState private var newPlaylistFocused: Bool
    @State private var playlistName: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var inEditMode: Bool = false

    private let buttonIconSize:CGFloat = 30.0
    
    init (appContext: AppContext, basePlaylist: Binding<Playlist?>) {
        self.appContext = appContext
        self.playlistManager = appContext.playlistManager
        self._basePlaylist = basePlaylist
    }

    var body: some View {
        
        VStack {
            HStack {
                Button (action: {   // New Playlist button
                    withAnimation (.easeInOut) {
                        inSavePlaylist = true
                        playlistName = ""
                        newPlaylistFocused = true
                    }
                }) {
                    StaticPlaylist.getDefaultImage ()
                        .resizable()
                       .frame (width: buttonIconSize, height: buttonIconSize)
                    Text ("New Handpicked Playlist")
                }
                .padding (.leading)
                .disabled (inEditMode)
                .accessibilityLabel ("Create New Playlist")
                
                Spacer ()
                
                Toggle (inEditMode ? "Done" : "Edit", isOn: Binding (
                    get: { inEditMode },
                    set: { newValue in
                        withAnimation (.easeInOut) {
                            inEditMode = newValue
                        }
                    }
                ))
                    .toggleStyle (.button)
                    .padding (.trailing)
            } // HStack
            
            if !inSavePlaylist {
                HStack {
                    Spacer ()
                    TextField ("", text:$playlistManager.filterText, prompt: Text ("Find"))
                        .padding ()
#if os(iOS)
                        .textInputAutocapitalization (.never)
#endif
                        .autocorrectionDisabled ()
                        .border (.blue, width: 1)
                        .clipShape (RoundedRectangle (cornerRadius: 12))
                        .clearableText ($playlistManager.filterText)
                        .onChange (of: playlistManager.filterText) {
                            NotificationCenter.default.post (name: .playlistFilterTextChange, object: playlistManager.filterText)
                        }
                    Spacer ()
                } // HStack
            }
            
            HStack {
                if inSavePlaylist {
                    Spacer ()
                    TextField ("", text:$playlistName, prompt: Text("New playlist name"))
                        .padding ()
#if os(iOS)
                        .textInputAutocapitalization (.never)
#endif
                        .autocorrectionDisabled ()
                        .overlay(
                            RoundedRectangle (cornerRadius: 10)
                                .stroke (Color.cyan, lineWidth: 2)
                        )
                        .clearableText ($playlistName)
                        .onSubmit {
                            createStaticPlaylist ()
                        }
                        .focused ($newPlaylistFocused)
                    Button (action: {   // Save
                        createStaticPlaylist ()
                    }) {
                        Image (systemName: "square.and.arrow.down")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .padding (.trailing)
                    .disabled (playlistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel ("Save New Playlist")
                    .alert (alertMessage, isPresented: $showAlert) {
                        Button ("OK", role: .none) { }
                    }
                    
                    Button (action: {       // Cancel
                        withAnimation (.easeOut) {
                            inSavePlaylist = false
                            newPlaylistFocused = false
                        }
                    }) {
                        Image (systemName: "xmark")
                            .resizable ()
                            .frame (width: buttonIconSize - 10, height: buttonIconSize - 10)
                    }
                    .padding (.trailing)
                    .accessibilityLabel ("Cancel creating Playlist")
                }
            } // HStack
            List (selection: $playlistManager.selectedId) {
                ForEach (playlistManager.getPlaylists (filterText: playlistManager.filterText)) { playlist in
                    PlaylistRow (playlistManager: playlistManager, playlist: playlist, inEditMode: inEditMode)
                        .deleteDisabled (playlistManager.canBeDeleted (playlist: playlist))
                }
                .listStyle (.plain)
                .onChange (of: playlistManager.selectedId) {
                    withAnimation (.easeInOut) {
                        if inEditMode { return }
                        guard let selectedId = playlistManager.selectedId else {
                            basePlaylist = nil
                            return
                        }
                    // Set basePlaylist - this change is caught by ContentView to switch to PlayablesView
                    self.basePlaylist = playlistManager.getPlaylist (id: selectedId)
                    }
                }
            } // List
        } // VStack
        .onAppear () {
            playlistManager.selectedId = nil
            inEditMode = false
        }
    } // Body: View
    
    private func createStaticPlaylist () {
        do {
            let name = playlistName.trimmingCharacters (in: .whitespacesAndNewlines)
            try playlistManager.createStaticPlaylist (name: name, propagateChange: true)
            playlistName = ""
            inSavePlaylist = false
            newPlaylistFocused = false
        } catch {
            switch error {
            case let ErrorPlaylistCreate.NullName(value):
                alertMessage = value
                showAlert = true
            case let ErrorPlaylistCreate.AlreadyExists(value):
                alertMessage = value
                showAlert = true
            default:
                alertMessage = "Create Failed: Unknown error"
                showAlert = true
            }
        }
    }
} // PlaylistView

public extension Notification.Name {
    static let playlistFilterTextChange = Notification.Name ("playlistFilterTextChange")
}

#Preview {
    @Previewable @State var basePlaylist: Playlist?
    if let appContext = my_music_appApp.appContext {
        PlaylistView (appContext: appContext, basePlaylist: $basePlaylist)
    }
}

