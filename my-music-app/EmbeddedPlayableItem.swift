//
//  MusicFile.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import Foundation
import AVKit

/// A PlayableItem that represents music files embedded in the application target's resource bundle.
/// It is mainly used to test the Music Player in the simulator.
class EmbeddedPlayableItem: PlayableItem {
    var suffix: String
    
    override var url: URL? {
        Bundle.main.url (forResource: name, withExtension: suffix)
    }
    
    init (type: PlayableType, id: Int, name: String, suffix suffixIn: String) {
        suffix = suffixIn
        super.init (type: type, id: id, name: name)
    }
}
 
