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
    var nowPlayableCommandHandler: NowPlayableCommandHandler
    var audioInterruptHandler: AudioInterruptHandler
    
    @State var tabSelection: Int
    @State var basePlaylist: Playlist?
    @State var switchToPlaylistView: Bool = false
    
    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager, settings: PlaylistSettings) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
        self.settings = settings
        self.nowPlayableCommandHandler = NowPlayableCommandHandler (playablesManager: playablesManager)
        self.audioInterruptHandler = AudioInterruptHandler (playablesManager: playablesManager)

        if settings.autoStart {
            /*
             if true {
            let playlist = settings.lastPlayed.playlist ?? playlistManager.allPlaylist
            self.playablesManager.set (basePlaylist: playlist)
            
            var lastPlayable = settings.lastPlayed.playable
            if nil == lastPlayable {
                let playables = playlist.getPlayables ()
                if nil != playables {
                    let count = playables!.count
                    if count > 0 {
                        lastPlayable = playables![0]
                    }
                }
            }
            
            // Following call forces an update of ListPlayables
            self.playablesManager.getListPlayables (filterText: "")
            self.playablesManager.setSelectedListPlayable (playable: lastPlayable!)
            self.playablesManager.play (fromStart: true)
             */

            self.tabSelection = 2
        } else {
            self.tabSelection = 1
        }
        
        nowPlayableCommandHandler.setupMediaPlayerNoticationView ()
    }
    
    var body: some View {
        TabView (selection: $tabSelection) {
            PlaylistView (playlistManager: playlistManager, basePlaylist: $basePlaylist)
                .tabItem {
                    DynamicPlaylist.getImage ()
                    Text ("Playlists")
                }
                .tag (1)
                .onChange (of: basePlaylist) {
                    if basePlaylist != nil {
                        playablesManager.set (basePlaylist: basePlaylist!, propagateChange: true)
                        tabSelection = 2
                    }
                }
            
            PlayablesView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings, switchToPlaylistView: $switchToPlaylistView)
                .tabItem {
                    PlayableItem.getDefaultImage ()
                    Text ("Songs")
                }
                .tag (2)
                .onChange (of: switchToPlaylistView) {
                    tabSelection = 1
                    switchToPlaylistView = false
                }
            
            SettingsView (settings: settings)
                .tag (3)
                .tabItem {
                    Text ("Settings")
                    Image (systemName: "gear")
                }
        }
        // .tabViewStyle (.page (indexDisplayMode: .never))
    }
}

#Preview {
    let settings = PlaylistSettings.shared ()
    let playlistManager = PlaylistManager.shared ()
    let playablesManager = PlayablesManager.shared ()
    ContentView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings)
}
