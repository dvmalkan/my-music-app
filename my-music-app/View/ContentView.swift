//
//  ContentView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI


struct ContentView: View {
    @ObservedObject var playlistProvider: PlaylistProvider
    
    @State private var filterText: String = ""
    @State private var inSavePlaylist = false
    @State private var playlistName: String = ""

    var body: some View {
        
        VStack {
            Text ("yo..play")
                .font (.title)
        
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
                    Button (action: {
                        inSavePlaylist = true
                    }) {
                        StaticPlaylist.getImage ()
                            .resizable()
                            .frame (width: 40, height: 40)
                        Text ("New Playlist")
                    }
                    .padding (.leading)
                    Spacer ()
                    if inSavePlaylist {
                        Button (action: {
                            createStatiePlaylist ()
                        }) {
                            Text ("Save")
                        }
                        .padding (.trailing)
                    }
                }
                HStack {
                    if inSavePlaylist {
                        Spacer ()
                        TextField ("", text:$playlistName, prompt: Text("Enter playlist name"))
                            .padding ()
                            .textInputAutocapitalization (.never)
                            .disableAutocorrection (true)
                            .overlay(
                                RoundedRectangle (cornerRadius: 10)
                                    .stroke (Color.cyan, lineWidth: 2)
                            )
                            .onSubmit {
                                createStatiePlaylist ()
                            }
                        Button (action: {
                            inSavePlaylist = false
                        }) {
                            Text ("Cancel")
                        }
                        .padding (.trailing)
                    }
                }
        
                List (playlistProvider.getPlaylists (filterText: filterText)) { playlist in
                    NavigationLink {
                        MusicPlayer (
                            playablesProvider: PlayablesProvider (allPlaylist: PlaylistProvider.allPlaylist!, selectedPlaylist: playlist),
                            playlistProvider: playlistProvider
                        )
                    } label: {
                        PlaylistRow (playlist: playlist)
                    }
                }
            }
        }
    }
    
    private func createStatiePlaylist () {
        let playlist = StaticPlaylist (name: playlistName)
        playlistProvider.addPlaylist (playlist: playlist)
        
        playlistName = ""
        inSavePlaylist = false
        print ("Static Playlist: \(playlist) created")
    }
}

#Preview {
    ContentView (playlistProvider: PlaylistProvider.get ())
}
