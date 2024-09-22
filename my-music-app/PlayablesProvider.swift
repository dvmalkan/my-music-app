//
//  PlayableProvider.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/19/24.
//

import Foundation
import MyUtilLib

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
    
    private func generateTokens (text: String) -> [String]? {
        if text.count <= 0 {
            return nil
        }
        ExpressionProcessor.generateTokens(inputText: text)
        let tokens = text.split (separator: "|", omittingEmptySubsequences: true)
        var trimmedTokens = [""]
        for token in tokens { trimmedTokens.append (token.trimmingCharacters(in: .whitespaces)) }
        return trimmedTokens
    }
    
    func updateCurrentPlayables () {
        let tokens = generateTokens (text: filterText)
        if tokens != nil && tokens!.count > 0 {
            currentPlayables = masterPlayables.filter {
                for token in tokens! {
                    if $0.name.localizedStandardContains (token) {
                        return true
                    }
                }
                
                guard let metadata = $0.playableItem.metadata else {
                    return false
                }
                for (_, value) in metadata.metadataDict {
                    for token in tokens! {
                        if value.localizedCaseInsensitiveContains (token) {
                            return true
                        }
                    }
                }
                
                return false
            }
        }
        else {
            currentPlayables = masterPlayables
        }
        
        updateSelectionIds ()
    }
    
    func sortCurrentPlayables (sortOrder: SortOrder) {
        switch sortOrder {
        case .Ascending:
            currentPlayables = currentPlayables.sorted { $0.name.localizedCaseInsensitiveCompare ($1.name) == ComparisonResult.orderedAscending }
        case .Descending:
            currentPlayables = currentPlayables.sorted { $0.name.localizedCaseInsensitiveCompare ($1.name) == ComparisonResult.orderedDescending }
        case .Shuffle:
            currentPlayables.shuffle ()
        }
    updateSelectionIds ()
    }
}
