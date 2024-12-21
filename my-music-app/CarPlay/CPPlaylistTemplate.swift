//
//  PlaylistTemplate.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/20/24.
//

import SwiftUI
import Playlist
import CarPlay

class CPPlaylistTemplate {
    @ObservedObject var playlistManager: PlaylistManager
    var playablesManager: PlayablesManager

    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
    }
    
    func getListTemplate () -> CPListTemplate {
        let playlists = playlistManager.getPlaylists (filterText: "")
        
        var items = [CPListItem] ()
        for playlist in playlists {
            // let item = CPPlaylistItem (playlist: playlist)
            
            let item = CPListItem (text: playlist.name, detailText: nil, image: playlist.getUIImage ())
            item.userInfo = playlist
            item.handler = { selectableItem, completion in
                debugPrint ("Selected item: \(playlist.name)")
                self.playablesManager.set (basePlaylist: playlist, propagateChange: true)
                completion ()
            }
            items.append(item)
        }
        
        let section = CPListSection (items: items)
        let listTemplate = CPListTemplate (title: "Playlists", sections: [section])
        
        return listTemplate
    }
}
