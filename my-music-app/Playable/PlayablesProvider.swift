//
//  PlayableProvider.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/19/24.
//

import Foundation
import MyUtilLib
import SetExpression

/// A PlayablesProvider manages the list of playables that a MusicPlayer lists.
class PlayablesProvider: ObservableObject {
    let allPlaylist: Playlist
    let selectedPlaylist: Playlist
    var masterPlayables: [Playable]?
    var currentPlayables: [Playable]?
    var inEditMode: Bool = false {
        didSet {
            if inEditMode {
                self.masterPlayables = allPlaylist.playables
                self.currentPlayables = allPlaylist.playables
            } else {
                self.masterPlayables = selectedPlaylist.playables
                self.currentPlayables = selectedPlaylist.playables
            }
            objectWillChange.send ()
        }
    }
    
    private var filterText: String = ""
    
    init (allPlaylist: Playlist, selectedPlaylist: Playlist) {
        self.allPlaylist = allPlaylist
        self.selectedPlaylist = selectedPlaylist
        if inEditMode {
            self.masterPlayables = allPlaylist.playables
            self.currentPlayables = allPlaylist.playables
        } else {
            self.masterPlayables = selectedPlaylist.playables
            self.currentPlayables = selectedPlaylist.playables
        }
    }
    
    private func updateSelectionIds () {
        if currentPlayables == nil { return }
        
        var selectionId = 0
        for playable in currentPlayables! {
            playable.selectionId = selectionId
            selectionId += 1
        }
    }
    
    func getCurrentPlayables (filterText: String) -> [Playable] {
        if (filterText != self.filterText) {
            self.filterText = filterText
            updateCurrentPlayables ()
        }
        
        return currentPlayables ?? [Playable] ()
    }
    
    private func updateCurrentPlayables () {
        if masterPlayables == nil {
            currentPlayables = nil
            return
        }
        
        let processor = SetExpressionProcessor (inputExpression: filterText)
        currentPlayables = masterPlayables!.filter {
            let (result, message) = try! processor.evaluate (setElement: $0)
            $0.filterMessage = message
            return result
        }
        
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
        if currentPlayables == nil {
            return
        }
        
        switch sortOrder {
        case .Ascending:
            currentPlayables = currentPlayables!.sorted { PlayablesProvider.comparePlayables (playable0: $0, playable1: $1, organizeBy: organizeBy) == ComparisonResult.orderedAscending }
        case .Descending:
            currentPlayables = currentPlayables!.sorted { PlayablesProvider.comparePlayables (playable0: $0, playable1: $1, organizeBy: organizeBy) == ComparisonResult.orderedDescending }
        case .Shuffle:
            currentPlayables!.shuffle ()
        }
    updateSelectionIds ()
    }
}
