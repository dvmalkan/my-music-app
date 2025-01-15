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
    let settings: PlaylistSettings
    private let cpGroupBy: CPGroupBy
    public private(set) var cpListTemplate: CPListTemplate
    private let updateDebouncer: Debouncer

    init (playablesManager: PlayablesManager, settings: PlaylistSettings) {
        self.playablesManager = playablesManager
        self.settings = settings
        self.cpGroupBy = CPGroupBy (playablesManager: playablesManager, settings: settings)
        
        cpListTemplate = CPListTemplate (title: "Songs", sections: [])
        cpListTemplate.tabImage = PlayableItem.getDefaultUIImage ()
        
        updateDebouncer = Debouncer (timeInterval: 0.5)
        
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistSelectedChange), name: .playlistSelectedChange, object: nil)
    }
    
    func set (interfaceController: CPInterfaceController?) {
        cpGroupBy.set (interfaceController: interfaceController)
    }
    
    @objc private func handlePlaylistSelectedChange (notification: NSNotification) {
        guard let playlistManager = notification.object as? PlaylistManager else { return }
        guard let selectedId = playlistManager.selectedId else { return }
        
        let basePlaylist = playlistManager.getPlaylist (id: selectedId)
        playablesManager.set (basePlaylist: basePlaylist!, propagateChange: true)
    }
    
    @objc func handleGroupByChange (notification: NSNotification) {
        self.updateListTemplate (filterText: playablesManager.filterText)
        self.cpGroupBy.handleGroupByChange (notification: notification)
    }
    
    func updateListTemplate (filterText: String) {
        // We always rebuild songsListSection, but delay build the actual songs list
        let songsListSection = buildSongsListSection (filterText: filterText)

        updateDebouncer.renewInterval ()
        updateDebouncer.handler = {
            self.delayedUpdateListTemplate (filterText: filterText, songsListSection: songsListSection)
        }
    }
    
    private func getListItem (listPlayable: ListPlayable) -> CPListItem? {
        if !groupIsExpanded(listPlayable: listPlayable) { return nil }
        
        var property = playablesManager.groupBy.getPlayableProperty ()
        if property == .Name {
            property = .Artist
        }
        let propValue = listPlayable.playable.playableItem.getProperty (property: property)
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
    
    private func delayedUpdateListTemplate (filterText: String, songsListSection: CPListSection) {
        let groupByListSection = cpGroupBy.buildRowListSection ()

        var sections = [CPListSection] ()
        sections.append (groupByListSection)
        sections.append (songsListSection)
        cpListTemplate.updateSections (sections)
    }
    
    private func buildSongsListSection (filterText: String) -> CPListSection {
        var items = [CPListItem] ()

        let listPlayables = playablesManager.getListPlayables (filterText: filterText)
        
        var foundSelected = false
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
        
        return CPListSection (items: items, header: "Songs", sectionIndexTitle: "S")
    }
    
    private func buildGroupByListSection () -> CPListSection {
        var items = [CPListItem] ()
        
        let groupByModel = self.settings.groupByModel
        for selectedGroupBy in groupByModel.selectedGroupByList {
            if selectedGroupBy.isSelected {
                let groupByValue = selectedGroupBy.item.rawValue
                let uiImage = UIImage (systemName: selectedGroupBy.item == playablesManager.groupBy ? "checkmark.circle.fill" : "checkmark.circle")
                let item = CPListItem (text: groupByValue, detailText: "", image: uiImage)
                item.handler = { selectableItem, completion in
                    groupByModel.setCurrentFrom (groupBy: selectedGroupBy.item, propagateChange: true)
                    self.playablesManager.set (groupBy: groupByModel.currentGroupBy, propagateChange: true)
                    completion ()
                } // handler
                items.append (item)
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
