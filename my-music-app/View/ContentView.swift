//
//  ContentView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/13/24.
//

import SwiftUI
import Playlist

public let PLAYLIST_VIEW_TAB_TAG = 1
public let PLAYABLES_VIEW_TAB_TAG = 2
public let LOCAL_FOLDER_VIEW_TAB_TAG = 3
public let SETTINGS_VIEW_TAB_TAG = 4

struct ContentView: View {
    var appContext: AppContext
    
    @State var tabSelection: Int
    @State var basePlaylist: Playlist?
    
    init (appContext: AppContext) {
        self.appContext = appContext
        self.tabSelection = PLAYABLES_VIEW_TAB_TAG
    }
    
    var body: some View {
        TabView (selection: $tabSelection) {
            PlaylistView (appContext: appContext, basePlaylist: $basePlaylist)
                .tag (PLAYLIST_VIEW_TAB_TAG)
                .tabItem {
                    SmartPlaylist.getDefaultImage ()
                    Text ("Playlists")
                }
                .onChange (of: basePlaylist) {
                    if let basePlaylist {
                        appContext.playablesManager.set (basePlaylist: basePlaylist, propagateChange: true)
                        tabSelection = PLAYABLES_VIEW_TAB_TAG
                    }
                }
            
            PlayablesView (appContext: appContext)
                .tag (PLAYABLES_VIEW_TAB_TAG)
                .tabItem {
                    PlayableItem.getDefaultImage ()
                    Text ("Songs")
                }
            
            FolderPlayablesView (appContext: appContext)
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
        // .tabViewStyle (.page (indexDisplayMode: .never))
        .onReceive (NotificationCenter.default.publisher (for: .switchToPlaylistView)) { notification in
            tabSelection = PLAYLIST_VIEW_TAB_TAG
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
