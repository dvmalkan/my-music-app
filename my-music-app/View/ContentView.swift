//
//  ContentView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/13/24.
//

import SwiftUI
import Playlist

struct ContentView: View {
    var playlistManager: PlaylistManager
    var playablesManager: PlayablesManager
    var settings: PlaylistSettings
    
    @State var tabSelection = 1
    @State var basePlaylist: Playlist?
    
    var body: some View {
        TabView (selection: $tabSelection) {
            PlaylistView (playlistManager: playlistManager, basePlaylist: $basePlaylist)
                .tag (1)
                .onChange (of: basePlaylist) {
                    if basePlaylist != nil {
                        playablesManager.set (basePlaylist: basePlaylist!)
                        tabSelection = 2
                    }
                }
            
            PlayableView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings)
                .tag (2)
            
            SettingsView (settings: settings)
                .tag (3)
        }
        .tabViewStyle (.page (indexDisplayMode: .never))
    }
}

#Preview {
    let settings = PlaylistSettings ()
    let allPlaylist = getAllPlaylist ()
    let playlistManager = PlaylistManager (allPlaylist: allPlaylist, loadMetadataTask: loadMetadataAsTask)
    let playablesManager = PlayablesManager (allPlaylist: allPlaylist, basePlaylist: allPlaylist)
    ContentView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings)
}
