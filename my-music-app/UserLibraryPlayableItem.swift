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
    
    init (id: Int, name: String, mediaItem mediaItemIn: MPMediaItem) {
        mediaItem = mediaItemIn
        super.init (id: id, name: name)
    }
    
    override func printMetaData () {
        guard let url = self.url else {
            print ("URL for Metadata fail")
            return
        }
        
        let asset = AVAsset (url: url)
        // let metadata = asset.metadata
        let metadata = asset.commonMetadata
        
        print ("**** Printing common meta data")
        for item in metadata {
            if let value = item.value {
                print("\(String(describing: item.commonKey?.rawValue)): \(value)")
            }
        }
    }
}
