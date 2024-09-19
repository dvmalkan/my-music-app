//
//  PlayableProvider.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/19/24.
//

import Foundation

/// A PlayablesProvider manages the list of playables that a MusicPlayer lists.
class PlayablesProvider {
    let masterPlayables: [Playable]
    var currentPlayables: [Playable]
    
    var filterText: String = "" {
        didSet {
            updateCurrentPlayables ()
        }
    }
    
    init (masterPlayables: [Playable]) {
        self.masterPlayables = masterPlayables
        currentPlayables = masterPlayables
    }
    
    private func updateSelectionIds () {
        var selectionId = 0
        for playable in currentPlayables {
            playable.selectionId = selectionId
            selectionId += 1
        }
    }
    
    func updateCurrentPlayables () {
        if filterText.count > 0 {
            currentPlayables = masterPlayables.filter { $0.filter (searchText: filterText) }
        }
        else {
            currentPlayables = masterPlayables
        }
        
    }
    
    func shuffleCurrentPlayables () {
        currentPlayables.shuffle ()
        updateSelectionIds()
    }
}
