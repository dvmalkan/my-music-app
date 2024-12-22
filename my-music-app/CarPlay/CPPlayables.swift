//
//  CPPlayables.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/21/24.
//

import SwiftUI
import Playlist
import CarPlay

class CPPlayables {
    @ObservedObject var playablesManager: PlayablesManager
    public private(set) var cpListTemplate: CPListTemplate

    init (playablesManager: PlayablesManager) {
        self.playablesManager = playablesManager
        cpListTemplate = CPListTemplate (title: "Songs", sections: [])
        cpListTemplate.tabImage = PlayableItem.getDefaultUIImage ()
    }
    
    func updateListTemplate () {
        let listPlayables = playablesManager.getListPlayables (filterText: "")
        
        var items = [CPListItem] ()
        for listPlayable in listPlayables {
            let item = CPListItem (text: listPlayable.playable.name, detailText: nil, image: listPlayable.playable.playableItem.getUIImage ())
            item.handler = { selectableItem, completion in
                debugPrint ("Selected item: \(listPlayable.playable.name)")
                self.playablesManager.currentListPlayable = listPlayable
                completion ()
            }
            items.append (item)
        }
        
        let section = CPListSection (items: items)
        cpListTemplate.updateSections ([section])
    }
}
