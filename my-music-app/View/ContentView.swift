//
//  ContentView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/13/24.
//

import SwiftUI
import Playlist

struct ContentView: View {
    var appContext: AppContext
    
    @State var tabSelection: Int
    @State var basePlaylist: Playlist?
    
    init (appContext: AppContext) {
        self.appContext = appContext
        self.tabSelection = 2
    }
    
    var body: some View {
        TabView (selection: $tabSelection) {
            PlaylistView (appContext: appContext, basePlaylist: $basePlaylist)
                .tag (1)
                .tabItem {
                    DynamicPlaylist.getDefaultImage ()
                    Text ("Playlists")
                }
                .onChange (of: basePlaylist) {
                    if let basePlaylist {
                        appContext.playablesManager.set (basePlaylist: basePlaylist, propagateChange: true)
                        tabSelection = 2
                    }
                }
            
            PlayablesView (appContext: appContext)
                .tag (2)
                .tabItem {
                    PlayableItem.getDefaultImage ()
                    Text ("Songs")
                }
            
            FolderPlayablesView (appContext: appContext)
                .tag (3)
                .tabItem {
                    Text ("Local")
                    Image (systemName: "note.text")
                }

            SettingsView (settings: appContext.playlistSettings)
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
    if let appContext = my_music_appApp.appContext {
        ContentView (appContext: appContext)
    }
}
