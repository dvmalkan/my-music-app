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
    var appContext: AppContext
    
    @State var tabSelection: Int
    @State var basePlaylist: Playlist?
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic
    
    init (appContext: AppContext) {
        self.appContext = appContext
        self.tabSelection = PLAY_VIEW_TAB_TAG
    }
    
    var body: some View {
        TabView (selection: $tabSelection) {
            
            NavigationSplitView (columnVisibility: $columnVisibility) {
                PlaylistView (appContext: appContext, basePlaylist: $basePlaylist)
            } detail: {
                if basePlaylist != nil {
                    PlayablesView (appContext: appContext, columnVisibility: $columnVisibility)
                } else {
                    ContentUnavailableView ("Select a Playlist", systemImage: "music.note.list", description: Text("Choose a playlist.")
                    )
                }
            }
            .tag (PLAY_VIEW_TAB_TAG)
            .tabItem {
                SmartPlaylist.getDefaultImage ()
                Text ("Play")
            }
            .onChange (of: basePlaylist) {
                if let basePlaylist {
                    appContext.playablesManager.set (basePlaylist: basePlaylist, propagateChange: true)
                }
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
        .onReceive (NotificationCenter.default.publisher (for: .receivedSharedFile)) { notification in
            tabSelection = LOCAL_FOLDER_VIEW_TAB_TAG
        }
    }
} // ContentView

#Preview {
    let appContext = my_music_appApp.getAppContext ()
    ContentView (appContext: appContext)
}
