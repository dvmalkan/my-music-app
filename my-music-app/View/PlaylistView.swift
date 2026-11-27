//
//  PlaylistView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI
import Playlist
import MyUtilLib

struct PlaylistView: View {
    let appContext: AppContext
    let isCompact: Bool
    @Binding var firstTime: Bool
    
    @ObservedObject var playlistManager: PlaylistManager

    @State private var selectedId: UUID? = nil
    @State private var filterTextField: String = ""
    @State private var inSavePlaylist = false
    @FocusState private var newPlaylistFocused: Bool
    @State private var playlistName: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var inEditMode: Bool = false
    @State private var showProUpgrade = false

    private let buttonIconSize:CGFloat = 30.0
    
    private let updateFilterTextDebouncer: Debouncer

    init (appContext: AppContext, isCompact: Bool, firstTime: Binding<Bool>) {
        self.appContext = appContext
        self.isCompact = isCompact
        self._firstTime = firstTime
        
        self.playlistManager = appContext.playlistManager
        
        self.updateFilterTextDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
    }

    var body: some View {
        
        VStack {
            if inSavePlaylist {
                HStack {
                    Spacer ()
                    TextField ("", text:$playlistName, prompt: Text ("New playlist name"))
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
            List (selection: $selectedId) {
                ForEach (playlistManager.getPlaylists (filterExpression: filterTextField)) { playlist in
                    PlaylistRow (appContext: appContext, playlist: playlist, inEditMode: inEditMode)
                        .tag (playlist.id)
                        .deleteDisabled (playlistManager.canBeDeleted (playlist: playlist))
                }
                .listStyle (.plain)
                .onChange (of: selectedId) {
                    withAnimation (.easeInOut) {
                        if inEditMode { return }
                        if let selectedId {
                            playlistManager.set (selectedId: selectedId, propagateChange: true)
                        }
                    }
                }
            } // List
        } // VStack
        .toolbar {
            ToolbarItem (placement: .topBarLeading) {
                Button (action: {
                    withAnimation (.easeInOut) {
                        if appContext.subscriptionManager.hasFullAccess {
                            filterTextField = ""
                            inSavePlaylist = true
                            playlistName = ""
                            newPlaylistFocused = true
                        } else {
                            showProUpgrade = true
                        }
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
            if isCompact {
                ToolbarItem (placement: .topBarTrailing) {
                    Button {
                        if let id = playlistManager.selectedId {
                            selectedId = id
                        }
                    } label: {
                        Image(systemName: "sidebar.left")
                    }
                }
            }
        }
        .searchable (text: $filterTextField, placement: .toolbar, prompt: "Find Playlists")
            .textInputAutocapitalization (.never)
            .disableAutocorrection (true)
        .onChange (of: filterTextField) {
            updateFilterTextDebouncer.renewInterval ()
            updateFilterTextDebouncer.handler = {
                self.updateFilterTextDebounced (filterText: filterTextField)
            }
        }
        .sheet (isPresented: $showProUpgrade) {
            ProUpgradeView (appContext: appContext, title: "Create New Handpicked Playlist", canBeDismissed: true)
        }
        .onAppear () {
            inEditMode = false
            
            if firstTime {
                firstTime = false
                
                DispatchQueue.main.async {
                    if self.selectedId == nil && playlistManager.selectedId != nil {
                        self.selectedId = playlistManager.selectedId
                    }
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
    
    private func updateFilterTextDebounced (filterText: String) {
        playlistManager.set (filterTextField: filterTextField, propagateChange: true)
    }
} // PlaylistView

public extension Notification.Name {
    static let playlistFilterTextChange = Notification.Name ("playlistFilterTextChange")
}

#Preview {
    @Previewable @State var firstTime: Bool = true
    let appContext = my_music_appApp.getAppContext ()
    PlaylistView (appContext: appContext, isCompact: true, firstTime: $firstTime)
}

