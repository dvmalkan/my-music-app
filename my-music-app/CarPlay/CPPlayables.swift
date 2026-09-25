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
    var playablesManager: PlayablesManager
    let settings: PlaylistSettings
    // public private(set) var songsListTemplate: CPListTemplate
    public private(set) var upNextListTemplate: CPListTemplate
    private let updateDebouncer: Debouncer

    init (playablesManager: PlayablesManager, settings: PlaylistSettings) {
        self.playablesManager = playablesManager
        self.settings = settings
        
        // songsListTemplate = CPListTemplate (title: "Songs", sections: [])
        // songsListTemplate.tabImage = PlayableItem.getDefaultUIImage ()
        
        upNextListTemplate = CPListTemplate (title: "Up Next", sections: [])
        
        updateDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
    }
    
    func updateListTemplate (filterText: String) {
        updateDebouncer.renewInterval ()
        updateDebouncer.handler = {
            self.delayedUpdateListTemplate (filterText: filterText)
        }
    }
    
    private func getListItem (listPlayable: ListPlayable) -> CPListItem? {
        if !groupIsExpanded(listPlayable: listPlayable) { return nil }
        
        var property = playablesManager.groupBy.getPlayableProperty ()
        if property == .Title {
            property = .Artist
        }
        let propValue = listPlayable.playable.playableItem.getProperty (property: property, forDisplay: true)
        let image = listPlayable.playable.playableItem.getUIImage ()?.scaledDown (maxDimension: 80)
        let item = CPListItem (text: listPlayable.playable.playableItem.getTitle (), detailText: propValue, image: image)
        item.handler = { [weak self] _, completion in
            guard let self else {
                completion ()
                return
            }
            
            if !listPlayable.playable.isPlaying (playContext: playablesManager.playContext) {
                playablesManager.selectedListPlayable = listPlayable
                playablesManager.play (fromStart: true)
                playablesManager.updateForSelectedChange (propagateChange: true)
            }
            completion ()
        } // handler
        return item
    }
    
    private func delayedUpdateListTemplate (filterText: String) {
        // let songsListSection = buildSongsListSection (filterText: filterText)
        let upNextListSection = buildUpNextListSection (filterText: filterText)

        // var sections = [CPListSection] ()
        // sections.append (songsListSection)
        // songsListTemplate.updateSections (sections)
        upNextListTemplate.updateSections ([upNextListSection])
    }
    
    private func buildSongsListSection (filterText: String) -> CPListSection {
        var items = [CPListItem] ()
        
        var count = 0
        let listPlayables = playablesManager.getListPlayables (filterExpression: filterText)
        for listPlayable in listPlayables {
            if let listItem = getListItem (listPlayable: listPlayable) {
                items.append (listItem)
                count += 1
                
                // Check if songs list size has been exceeded
                if settings.maxCPSongsListSize > 0 && count > settings.maxCPSongsListSize { break }
            }
        }
        
        let header = "Songs - \(count > settings.maxCPSongsListSize ? settings.maxCPSongsListSize : count)"
        return CPListSection (items: items, header: header, sectionIndexTitle: "")
    }
        
    private func buildUpNextListSection (filterText: String) -> CPListSection {
        var items = [CPListItem] ()

        var count = 0
        let listPlayables = playablesManager.getListPlayables (filterExpression: filterText)
        
        var foundSelected = false
        // Step1: Skip to selected, and then add from selected to end of list
        for listPlayable in listPlayables {
            if !foundSelected && playablesManager.selectedListPlayable != listPlayable { continue }
            foundSelected = true
            
            if let listItem = getListItem (listPlayable: listPlayable) {
                items.append (listItem)
                count += 1
                
                // Check if songs list size has been exceeded
                if settings.maxCPUpNextListSize > 0 && count > settings.maxCPUpNextListSize { break }
            }
        }
        
        if count < settings.maxCPUpNextListSize {
            if foundSelected {
                // Step2: Add upto selected
                for listPlayable in listPlayables {
                    if playablesManager.selectedListPlayable == listPlayable { break }
                    
                    if let listItem = getListItem (listPlayable: listPlayable) {
                        items.append (listItem)
                        count += 1
                        
                        // Check if songs list size has been exceeded
                        if settings.maxCPUpNextListSize > 0 && count > settings.maxCPUpNextListSize { break }
                    }
                }
            } else {
                // If in Step1, no selected is found, then add from beginning
                for listPlayable in listPlayables {
                    if let listItem = getListItem (listPlayable: listPlayable) {
                        items.append (listItem)
                        count += 1
                        
                        // Check if songs list size has been exceeded
                        if settings.maxCPUpNextListSize > 0 && count > settings.maxCPUpNextListSize { break }
                    }
                }
            }
        }
        
        return CPListSection (items: items)
    }
}
    

private func groupIsExpanded (listPlayable: ListPlayable) -> Bool {
    guard let listPlayableGroup = listPlayable.listPlayableGroup else { return true }
    return listPlayableGroup.isExpanded
}

#endif
