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
        cpListTemplate.tabImage = SmartPlaylist.getDefaultUIImage ()
        updateDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
    }
    
    func updateListTemplate (filterText: String) {
        updateDebouncer.renewInterval ()
        updateDebouncer.handler = {
            self.updateListTemplateDebounced (filterText: filterText)
        }
    }
    
    private func updateListTemplateDebounced (filterText: String) {
        let playlists = playlistManager.getPlaylists (filterExpression: filterText)
        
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
            item.handler = {  _, completion in
                do {
                    let appContext = my_music_appApp.getAppContext ()
                    let actionContext = appContext.actionContext
                    let actionManager = actionContext.actionManager
                    
                    let action = PlayPlaylistAction (playlistID: playlist.id)
                    try actionManager.perform (action: action, actionContext: actionContext)
                } catch {
                    print ("Error playing playlist \(playlist.name): \(error)")
                }
                completion ()
            }
            items.append (item)
        }
        
        let section = CPListSection (items: items)
        cpListTemplate.updateSections ([section])
    }
}

#endif

