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
    @State private var showingProUpgrade = false
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    init (appContext: AppContext) {
        self.appContext = appContext
        self.tabSelection = PLAY_VIEW_TAB_TAG
    }
    
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 6) {
                switch appContext.subscriptionManager.level {
                case .trial:
                    VStack {
                        Text ("\(appContext.applicationName) · Trial · \(appContext.subscriptionManager.trialDaysRemaining) days left")
                            .foregroundStyle (.secondary)
                        
                        Button ("Upgrade to Pro") {
                            showingProUpgrade = true
                        }
                        .font (.caption)
                    }
                    
                case .free:
                    VStack {
                        Text ("\(appContext.applicationName)· Free · Limited Functionality")
                            .foregroundStyle (.secondary)
                        Button ("Upgrade to Pro") {
                            showingProUpgrade = true
                        }
                        .font (.caption)
                    }

                case .pro:
                    EmptyView ()
                }
            }
            
            TabView (selection: $tabSelection) {
                
                PlayNavigationView (appContext: appContext)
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
                    .disabled (!appContext.subscriptionManager.hasFullAccess)
                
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
            .sheet (isPresented: $showingProUpgrade) {
                ProUpgradeView (appContext: appContext)
            }
        } // VStack
    }
} // ContentView

#Preview {
    let appContext = my_music_appApp.getAppContext ()
    ContentView (appContext: appContext)
}
