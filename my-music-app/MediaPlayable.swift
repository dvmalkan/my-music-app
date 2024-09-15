//
//  MediaPlayable.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/11/24.
//

import Foundation
import MediaPlayer

/// A Playable that is based on MPMediaItem.
class MediaPlayable: AudioPlayable {
    var mediaItem: MPMediaItem
    
    override var url: URL? {
        mediaItem.value (forProperty: MPMediaItemPropertyAssetURL) as? URL
    }
    
    init (id: Int, name: String, mediaItem mediaItemIn: MPMediaItem) {
        mediaItem = mediaItemIn
        super.init (id: id, name: name, suffix: "")
    }
    
}
