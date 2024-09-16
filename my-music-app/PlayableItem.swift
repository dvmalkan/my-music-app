//
//  PlayableItem.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/16/24.
//

import Foundation

/// A base class that represents a music/audio item
class PlayableItem : Hashable, Identifiable {
    let id: Int
    let name: String
    
    // URL is a readonly computed property, that sub-types are expected to implement
    var url: URL? {
       return nil
    }


    init (id idIn: Int, name: String) {
        id = idIn
        self.name = name
    }
    
    // To conform with Equatable protocol
    static func == (lhs: PlayableItem, rhs: PlayableItem) -> Bool {
        return lhs.id == rhs.id
    }

    // To conform with Hashable protocol
    func hash (into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    func printMetaData () {
        print ("No metadata")
    }
}
