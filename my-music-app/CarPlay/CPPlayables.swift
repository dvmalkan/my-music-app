//
//  CPPlayables.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/21/24.
//

#if os(iOS)

import SwiftUI
import Playlist
import CarPlay
import MyUtilLib

class CPPlayables {
    @ObservedObject var playablesManager: PlayablesManager
    public private(set) var cpListTemplate: CPListTemplate
    private let updateDebouncer: Debouncer

    init (playablesManager: PlayablesManager) {
        self.playablesManager = playablesManager
        cpListTemplate = CPListTemplate (title: "Songs", sections: [])
        cpListTemplate.tabImage = PlayableItem.getDefaultUIImage ()
        updateDebouncer = Debouncer (timeInterval: 1.0)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistSelectedChange), name: .playlistSelectedChange, object: nil)
    }
    
    @objc func handlePlaylistSelectedChange (notification: NSNotification) {
        guard let playlistManager = notification.object as? PlaylistManager else { return }
        guard let selectedId = playlistManager.selectedId else { return }
        
        let basePlaylist = playlistManager.getPlaylist (id: selectedId)
        playablesManager.set (basePlaylist: basePlaylist!, propagateChange: true)
    }
        
    func updateListTemplate (filterText: String) {
        updateDebouncer.renewInterval ()
        updateDebouncer.handler = {
            self.updateListTemplateDebounced(filterText: filterText)
        }
    }
    
    private func getListItem (listPlayable: ListPlayable) -> CPListItem? {
        if !groupIsExpanded(listPlayable: listPlayable) { return nil }
        
            let propValue = listPlayable.playable.playableItem.getProperty (property: .Artist)
            let item = CPListItem (text: listPlayable.playable.name, detailText: propValue, image: listPlayable.playable.playableItem.getUIImage ())
        item.handler = { selectableItem, completion in
            self.playablesManager.selectedListPlayable = listPlayable
            if !listPlayable.playable.isPlaying () {
                self.playablesManager.play (fromStart: false)
                self.playablesManager.updateNowPlayingInfo ()
            }
            completion ()
        } // handler
        return item
    }
    
    private func updateListTemplateDebounced (filterText: String) {
        let listPlayables = playablesManager.getListPlayables (filterText: filterText)
        
        var foundSelected = false
        var items = [CPListItem] ()
        // Step1: Skip to selected, and then add from selected to end of list
        for listPlayable in listPlayables {
            if !foundSelected && playablesManager.selectedListPlayable != listPlayable { continue }
            foundSelected = true
            
            let listItem = getListItem (listPlayable: listPlayable)
            if nil != listItem {
                items.append (listItem!)
            }
        }
        
        if foundSelected {
            // Step2: Add upto selected
            for listPlayable in listPlayables {
                if playablesManager.selectedListPlayable != listPlayable { break }
                
                let listItem = getListItem (listPlayable: listPlayable)
                if nil != listItem {
                    items.append (listItem!)
                }
            }
        } else {
            // If in Step1, no selected is found, then add all
            for listPlayable in listPlayables {
                let listItem = getListItem (listPlayable: listPlayable)
                if nil != listItem {
                    items.append (listItem!)
                }
            }
        }
        
        let section = CPListSection (items: items)
        cpListTemplate.updateSections ([section])
    }
}

private func groupIsExpanded (listPlayable: ListPlayable) -> Bool {
    guard let listPlayableGroup = listPlayable.listPlayableGroup else { return true }
    return listPlayableGroup.isExpanded
}

#endif
