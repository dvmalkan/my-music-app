//
//  ContentView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/13/24.
//

import SwiftUI
import Playlist

public let PLAY_VIEW_TAB_TAG = 1
public let LOCAL_FOLDER_VIEW_TAB_TAG = 2
public let SETTINGS_VIEW_TAB_TAG = 3

struct ContentView: View {
    let appContext: AppContext
    
    @State var firstTime: Bool = true
    @State var tabSelection: Int
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic
    
    init (appContext: AppContext) {
        self.appContext = appContext
        self.tabSelection = PLAY_VIEW_TAB_TAG
    }
    
    var body: some View {
        TabView (selection: $tabSelection) {
            
            NavigationSplitView (columnVisibility: $columnVisibility) {
                PlaylistView (appContext: appContext, firstTime: $firstTime)
                    .navigationTitle ("Playlists")
            } detail: {
                PlayablesView (appContext: appContext)
            }
            .tag (PLAY_VIEW_TAB_TAG)
            .tabItem {
                Text ("Play")
                SmartPlaylist.getDefaultImage ()
            }
            
            EditorNavigationView (appContext: appContext)
                .tag (LOCAL_FOLDER_VIEW_TAB_TAG)
                .tabItem {
                    Text ("Local")
                    Image (systemName: "note.text")
                }

            SettingsView (settings: appContext.playlistSettings)
                .tag (SETTINGS_VIEW_TAB_TAG)
                .tabItem {
                    Text ("Settings")
                    Image (systemName: "gear")
                }
        } // TabView
        .onAppear () {
            let playlistManager = appContext.playlistManager
            if playlistManager.selectedId == nil {
                let lastPlayedPlaylist = playlistManager.getLastPlayedPlaylist ()
                
                if let lastPlayedPlaylist {
                    playlistManager.set (selectedId: lastPlayedPlaylist.id, propagateChange: true)
                }
            }
        }
        .onReceive (NotificationCenter.default.publisher (for: .receivedSharedFile)) { notification in
            tabSelection = LOCAL_FOLDER_VIEW_TAB_TAG
        }
    }
} // ContentView

#Preview {
    let appContext = my_music_appApp.getAppContext ()
    ContentView (appContext: appContext)
}
