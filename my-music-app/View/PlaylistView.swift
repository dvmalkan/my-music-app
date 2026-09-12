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
            if inSavePlaylist {
                HStack {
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
                } // HStack
            }
            List (selection: $playlistManager.selectedId) {
                ForEach (playlistManager.getPlaylists (filterExpression: playlistManager.filterTextField)) { playlist in
                    PlaylistRow (appContext: appContext, playlist: playlist, inEditMode: inEditMode)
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
        .toolbar {
                ToolbarItem (placement: .topBarLeading) {
                    Button(action: {
                        withAnimation (.easeInOut) {
                            playlistManager.filterTextField = ""
                            inSavePlaylist = true
                            playlistName = ""
                            newPlaylistFocused = true
                        }
                    }) {
                        Label ("New Handpicked Playlist", systemImage: "hand.tap")
                    }
                    .disabled (inEditMode || inSavePlaylist)
                    .accessibilityLabel ("Create New Handpicked Playlist")
                }

                ToolbarItem (placement: .topBarTrailing) {
                    Toggle (
                        inEditMode ? "Done" : "Edit",
                        isOn: Binding (
                            get: { inEditMode },
                            set: { newValue in
                                withAnimation (.easeInOut) {
                                    inEditMode = newValue
                                }
                            }
                        )
                    )
                    .toggleStyle (.button)
                    .disabled (inSavePlaylist)
                }
            }
        .searchable (text: $playlistManager.filterTextField, placement: .toolbar, prompt: "Find Playlists")
            .textInputAutocapitalization (.never)
            .disableAutocorrection (true)
        .onChange (of: playlistManager.filterTextField) {
            NotificationCenter.default.post (name: .playlistFilterTextChange, object: playlistManager.filterTextField)
        }
        .onAppear () {
            inEditMode = false
            
            if playlistManager.selectedId == nil {
                let playlists = playlistManager.getPlaylists (filterExpression: playlistManager.filterTextField)
                
                if let firstPlaylist = playlists.first {
                    playlistManager.selectedId = firstPlaylist.id
                }
            }
        }
    } // Body: View
    
    private func createStaticPlaylist () {
        do {
            let action = CreateHandpickedPlaylistAction (playlistName: playlistName)
            try action.perform (actionContext: appContext.actionContext)
            playlistName = ""
            inSavePlaylist = false
            newPlaylistFocused = false
        } catch {
            switch error {
            case let ErrorPlaylist.CreateError(value):
                alertMessage = value
                showAlert = true
            default:
                alertMessage = "Create Failed: \(error)"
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
    let appContext = my_music_appApp.getAppContext ()
    PlaylistView (appContext: appContext, basePlaylist: $basePlaylist)
}

