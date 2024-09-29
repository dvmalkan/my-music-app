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
    
    init (type: PlayableType, id: Int, name: String, mediaItem: MPMediaItem) {
        self.mediaItem = mediaItem
        super.init (type: type, id: id, name: name)
    }
    
    override func getProperty (property: PlayableProperty?) -> String? {
        guard let property = property else { return nil }
        
        switch property {
        case .Album:
            return mediaItem.albumTitle
        case .Artist:
            return mediaItem.artist
        case .Composer:
            return mediaItem.comments
        case .Genre:
            return mediaItem.genre
        case .Language:
            return nil // not supported by MPMediaItem
        case .Title:
            return mediaItem.title
        case .Track:
            return String (mediaItem.albumTrackNumber)
        case .Year:
            guard let releaseDate = mediaItem.releaseDate else { return nil }
            let dateFormatter = DateFormatter ()
            dateFormatter.dateFormat = "yyyy"
            let year: String = dateFormatter.string (from: releaseDate)
            return year
        }
    }
}
