//
//  PlaylistTemplate.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/20/24.
//

import SwiftUI
import Playlist
import CarPlay

class CPPlaylist {
    @ObservedObject var playlistManager: PlaylistManager

    init (playlistManager: PlaylistManager) {
        self.playlistManager = playlistManager
    }
    
    func getListTemplate () -> CPListTemplate {
        let playlists = playlistManager.getPlaylists (filterText: "")
        
        var items = [CPListItem] ()
        for playlist in playlists {
            let item = CPListItem (text: playlist.name, detailText: nil, image: playlist.getUIImage ())
            item.handler = { selectableItem, completion in
                debugPrint ("Selected item: \(playlist.name)")
                self.playlistManager.selectedId = playlist.id
                completion ()
            }
            items.append(item)
        }
        
        let section = CPListSection (items: items)
        let listTemplate = CPListTemplate (title: "Playlists", sections: [section])
        listTemplate.tabImage = StaticPlaylist.getUIImage ()

        return listTemplate
    }
}
