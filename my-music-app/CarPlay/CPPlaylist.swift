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
import UIKit

class CPPlaylist {
    private let playlistManager: PlaylistManager
    private let playablesManager: PlayablesManager
    private let imageCache: ImageCache
        
    public private(set) var cpListTemplate: CPListTemplate
    private let updateDebouncer: Debouncer

    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
        self.imageCache = ImageCache ()
        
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
    
    private func playSelection () {
        let listPlayables = playablesManager.getListPlayables (filterText: playablesManager.filterText)
        if listPlayables.count > 0 {
            playablesManager.selectedListPlayable = listPlayables[0]
        }

        playablesManager.play (fromStart: true)
    }
    
    private func updateListTemplateDebounced (filterText: String) {
        let playlists = playlistManager.getPlaylists (filterText: filterText)
        
        var items = [CPListItem] ()
        for playlist in playlists {
            let key = playlist.imageName
            var cachedImage = imageCache.image (for: key)
            if cachedImage == nil {
                if let playlistImage = playlist.getUIImage ()?.scaledDown (maxDimension: 80).withRenderingMode (.alwaysTemplate) {
                    cachedImage = playlistImage
                    imageCache.set (playlistImage, for: key)
                }
            }

            let item = CPListItem (text: playlist.name, detailText: playlist.description, image: cachedImage)
            item.handler = { [weak self] _, completion in
                guard let self else {
                    completion ()
                    return
                }
                
                self.playlistManager.set (selectedId: playlist.id, propagateChange: true)
                self.playSelection ()
                completion ()
            }
            items.append(item)
        }
        
        let section = CPListSection (items: items)
        cpListTemplate.updateSections ([section])
    }
}

#endif

