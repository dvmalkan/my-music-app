//
//  MediaPlayable.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/11/24.
//

import Foundation
import MediaPlayer

/// A PlayableItem that represents an audio item in the user's media library (manually downloaded audio data)
class UserLibraryPlayableItem: PlayableItem {
    var mediaItem: MPMediaItem
    
    override var url: URL? {
        mediaItem.value (forProperty: MPMediaItemPropertyAssetURL) as? URL
    }
    
    init (id: Int, name: String, mediaItem: MPMediaItem) {
        self.mediaItem = mediaItem
        super.init (id: id, name: name)
    }
}
