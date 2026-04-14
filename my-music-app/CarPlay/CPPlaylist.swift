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
    var playlistManager: PlaylistManager
    var playablesManager: PlayablesManager
        
    public private(set) var cpListTemplate: CPListTemplate
    private let updateDebouncer: Debouncer

    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
        
        cpListTemplate = CPListTemplate (title: "Playlists", sections: [])
        cpListTemplate.tabImage = DynamicPlaylist.getDefaultUIImage ()
        updateDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
    }
    
    func updateListTemplate (filterText: String) {
        updateDebouncer.renewInterval ()
        updateDebouncer.handler = {
            self.updateListTemplateDebounced (filterText: filterText)
        }
    }
    
    private func playSelection (fromStart: Bool) {
        let listPlayables = playablesManager.getListPlayables (filterText: playablesManager.filterText)
        if listPlayables.count > 0 {
            playablesManager.selectedListPlayable = listPlayables[0]
        }

        playablesManager.play (fromStart: fromStart)
    }
    
    private func updateListTemplateDebounced (filterText: String) {
        let playlists = playlistManager.getPlaylists (filterText: filterText)
        
        var items = [CPListItem] ()
        for playlist in playlists {
            let image = playlist.getUIImage ()?.withRenderingMode (.alwaysTemplate)
            let item = CPListItem (text: playlist.name, detailText: playlist.description, image: image)
            item.handler = { selectableItem, completion in
                self.playlistManager.set (selectedId: playlist.id, propagateChange: true)
                self.playSelection (fromStart: true)
                completion ()
            }
            items.append(item)
        }
        
        let section = CPListSection (items: items)
        cpListTemplate.updateSections ([section])
    }
}

#endif

