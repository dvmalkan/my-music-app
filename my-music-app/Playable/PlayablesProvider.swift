//
//  PlayableProvider.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/19/24.
//

import Foundation
import MyUtilLib
import SetExpression

/// A PlayablesProvider manages & provides the list of playables that a MusicPlayer lists.
class PlayablesProvider: ObservableObject {
    private let allPlaylist: StaticPlaylist
    let selectedPlaylist: Playlist
    
    private var workingPlaylist: DynamicPlaylist?
    private var filterText: String?
    
    var workingPlayables: [Playable]?
    
    private var inEditMode: Bool?
    
    init (allPlaylist: StaticPlaylist, selectedPlaylist: Playlist) {
        self.allPlaylist = allPlaylist
        self.selectedPlaylist = selectedPlaylist
        setInEditMode (inEditMode: false)
    }
    
    func setInEditMode (inEditMode: Bool) {
        if self.inEditMode != nil && self.inEditMode! == inEditMode {
            return  // Nothing to do
        }
            
        self.inEditMode = inEditMode
        
        if inEditMode {
            workingPlaylist = DynamicPlaylist (basePlaylist: allPlaylist, name: "working", filterExpression: filterText)
        } else {
            workingPlaylist = DynamicPlaylist (basePlaylist: selectedPlaylist, name: "working", filterExpression: filterText)
        }
        objectWillChange.send ()
    }
    
    private func updateSelectionIds () {
        if workingPlayables == nil { return }
        
        var selectionId = 0
        for playable in workingPlayables! {
            playable.selectionId = selectionId
            selectionId += 1
        }
    }
    
    func getCurrentPlayables (filterText: String) -> [Playable] {
        print ("In Provider:getCurrentPlayables -\(filterText)-, :\(self.filterText ?? "xxx"):")
        if (filterText != self.filterText) {
            print ("if not equal")
            workingPlaylist?.setFilterExpression (filterExpression: filterText)
            updateCurrentPlayables ()
        }
        
        return workingPlayables ?? [Playable] ()
    }
    
    private func updateCurrentPlayables () {
        guard let workingPlaylist = self.workingPlaylist else { return }
        workingPlayables = workingPlaylist.getPlayables ()
        updateSelectionIds ()
    }
    
    private static func comparePlayables (playable0: Playable, playable1: Playable, organizeBy: PlayableProperty?) -> ComparisonResult {
        let propValue0 = (organizeBy != nil) ? playable0.playableItem.getProperty (property: organizeBy!) : nil
        let propValue1 = (organizeBy != nil) ? playable1.playableItem.getProperty (property: organizeBy!) : nil
        
        var compare = ComparisonResult.orderedSame
        if propValue0 == nil {
            if propValue1 == nil {
                compare = ComparisonResult.orderedSame
            } else {
                compare = ComparisonResult.orderedAscending
            }
        }
        else if propValue1 == nil { compare = ComparisonResult.orderedDescending }
        else { compare = propValue0!.localizedCaseInsensitiveCompare (propValue1!) }
        
        if compare == ComparisonResult.orderedSame {
            compare = playable0.name.localizedCaseInsensitiveCompare (playable1.name)
        }
        
        return compare
    }
        
    func sortCurrentPlayables (sortOrder: SortOrder, organizeBy: PlayableProperty?) {
        if workingPlayables == nil {
            return
        }
        
        switch sortOrder {
        case .Ascending:
            workingPlayables = workingPlayables!.sorted { PlayablesProvider.comparePlayables (playable0: $0, playable1: $1, organizeBy: organizeBy) == ComparisonResult.orderedAscending }
        case .Descending:
            workingPlayables = workingPlayables!.sorted { PlayablesProvider.comparePlayables (playable0: $0, playable1: $1, organizeBy: organizeBy) == ComparisonResult.orderedDescending }
        case .Shuffle:
            workingPlayables!.shuffle ()
        }
    updateSelectionIds ()
    }
}
