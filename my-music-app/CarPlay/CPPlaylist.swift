//
//  PlaylistTemplate.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/20/24.
//

#if os(iOS)

import SwiftUI
import Playlist
import CarPlay
import MyUtilLib

class CPPlaylist {
    @ObservedObject var playlistManager: PlaylistManager
    public private(set) var cpListTemplate: CPListTemplate
    private let updateDebouncer: Debouncer

    init (playlistManager: PlaylistManager) {
        self.playlistManager = playlistManager
        cpListTemplate = CPListTemplate (title: "Playlists", sections: [])
        cpListTemplate.tabImage = DynamicPlaylist.getDynamicUIImage ()
        updateDebouncer = Debouncer (timeInterval: 1.0)
    }
    
    func updateListTemplate (filterText: String) {
        updateDebouncer.renewInterval ()
        updateDebouncer.handler = {
            self.updateListTemplateDebounced (filterText: filterText)
        }
    }
    
    private func updateListTemplateDebounced (filterText: String) {
        let playlists = playlistManager.getPlaylists (filterText: filterText)
        
        var items = [CPListItem] ()
        for playlist in playlists {
            let item = CPListItem (text: playlist.name, detailText: playlist.description, image: playlist.getUIImage ())
            item.handler = { selectableItem, completion in
                self.playlistManager.set (selectedId: playlist.id, propagateChange: true)
                completion ()
            }
            items.append(item)
        }
        
        let section = CPListSection (items: items)
        cpListTemplate.updateSections ([section])
    }
}

#endif
