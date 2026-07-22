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
    
    @State var tabSelection: Int
    @State var basePlaylist: Playlist?
    
    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager, settings: PlaylistSettings) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
        self.settings = settings
        self.tabSelection = 2
    }
    
    var body: some View {
        TabView (selection: $tabSelection) {
            PlaylistView (playlistManager: playlistManager, basePlaylist: $basePlaylist)
                .tag (1)
                .tabItem {
                    DynamicPlaylist.getDefaultImage ()
                    Text ("Playlists")
                }
                .onChange (of: basePlaylist) {
                    if let basePlaylist {
                        playablesManager.set (basePlaylist: basePlaylist, propagateChange: true)
                        tabSelection = 2
                    }
                }
            
            PlayablesView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings)
                .tag (2)
                .tabItem {
                    PlayableItem.getDefaultImage ()
                    Text ("Songs")
                }
            
            FolderPlayablesView (folderPlaylist: playlistManager.localFolderPlaylist)
                .tag (3)
                .tabItem {
                    Text ("Local")
                    Image (systemName: "folder.badge.gearshape")
                }

            SettingsView (settings: settings)
                .tag (4)
                .tabItem {
                    Text ("Settings")
                    Image (systemName: "gear")
                }
        } // TabView
        // .tabViewStyle (.page (indexDisplayMode: .never))
        .onReceive (NotificationCenter.default.publisher (for: .switchToPlaylistView)) { notification in
            tabSelection = 1
        }
        .onReceive (NotificationCenter.default.publisher (for: .receivedSharedFile)) { notification in
            tabSelection = 3
        }
    }
} // ContentView

#Preview {
    let settings = PlaylistSettings.shared ()
    let playlistManager = PlaylistManager.shared ()
    let playablesManager = PlayablesManager.shared ()
    ContentView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings)
}
