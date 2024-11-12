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
    
    @State private var filterText: String = ""
    @State private var inSavePlaylist = false
    @FocusState private var newPlaylistFocused: Bool
    @State private var playlistName: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var inRenameMode: Bool = false
    
    var body: some View {
        
        VStack {
            Text ("yo..play")
            
            NavigationStack {
                HStack {
                    Spacer ()
                    TextField ("", text:$filterText, prompt: Text("Find"))
                        .padding ()
                        .textInputAutocapitalization (.never)
                        .disableAutocorrection (true)
                        .overlay(
                            RoundedRectangle (cornerRadius: 10)
                                .stroke (Color.cyan, lineWidth: 2)
                        )
                    Spacer ()
                }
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
                    Toggle ("", isOn: $inRenameMode)
                        .padding (.trailing)
                }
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
                        Button (action: {
                            createStaticPlaylist ()
                        }) {
                            Text ("Save")
                        }
                        .padding (.trailing)
                        .alert (alertMessage, isPresented: $showAlert) {
                            Button ("OK", role: .cancel) { }
                        }
                        Button (action: {
                            inSavePlaylist = false
                            newPlaylistFocused = false
                        }) {
                            Text ("Cancel")
                        }
                        .padding (.trailing)
                    }
                }
                List {
                    ForEach (playlistManager.getPlaylists (filterText: filterText)) { playlist in
                        NavigationLink {
                            PlayableView (
                                playablesManager: PlayablesManager (
                                    allPlaylist: playlistManager.allPlaylist,
                                    basePlaylist: playlist),
                                playlistManager: playlistManager
                            )
                        } label: {
                            PlaylistRow (playlist: playlist, canBeRenamed: inRenameMode, playlistName: playlist.name)
                        }
                        .deleteDisabled (playlist.isReadOnly)
                    }
                    .onDelete(perform: removeRows)
                }
                .listStyle (.plain)
            }
        }
    }
    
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
}
    
#Preview {
    let allPlaylist = getAllPlaylist ()
    let playlistManager = PlaylistManager (allPlaylist: allPlaylist, loadMetadataTask: loadMetadataAsTask)
    PlaylistView (playlistManager: playlistManager)
}
