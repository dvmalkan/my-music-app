//
//  PlayableItem.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/16/24.
//

import Foundation
import SwiftUI

/// A base class that represents a music/audio item
class PlayableItem : Hashable, Identifiable {
    let id: Int
    let name: String
    var metadata: Metadata?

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
    
    func filter (searchText: String) -> Bool {
        return name.localizedCaseInsensitiveContains (searchText)
    }
    
    func getAlbum () -> String? {
        guard let metadata = metadata else {
            return nil
        }
        
        guard let name = metadata.metadataDict["id3/TALB"] else {
            return nil
        }
        
        return name
    }
    
    func getImage () -> Image {
        let defaultImageName = "waveform"
        
        guard let metadata = metadata else {
            return Image (systemName: defaultImageName)
        }
        
        guard let uiimage = metadata.uiimage else {
            return Image (systemName: defaultImageName)
        }
        
        return Image (uiImage: uiimage)
    }

    func printMetadata () {
        guard let metadata = self.metadata else {
            print ("MetadataDict not loaded for item \(self.name)")
            return
        }
            
        metadata.printData ()
    }
}
