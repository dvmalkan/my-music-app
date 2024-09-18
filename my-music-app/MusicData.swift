//
//  MusicData.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import Foundation
import MediaPlayer

class MusicData {
#if targetEnvironment(simulator)
    static var resourcePlayableList: [Playable]?
#else
    static var resourcePlayableList: [Playable]?
    static var songPlayableList: [Playable]?
#endif
    
    static func setup () {
#if targetEnvironment(simulator)
        resourcePlayableList = extractMusicItemsFromSimulatorResourceBundle ()
#else
        resourcePlayableList = extractMusicItemsFromSimulatorResourceBundle ()
        songPlayableList = extractMusicItemsFromUserLibrary ()
#endif
    }
}

let suffixList = ["m4a", "mp3"]

private func extractMusicItemsFromSimulatorResourceBundle () -> [Playable] {
    var playableList = [Playable] ()
    
    let fm = FileManager.default
    let path = Bundle.main.resourcePath!
    
    do {
        let items = try! fm.contentsOfDirectory (atPath: path)
        
        var id = 0
        for item in items {
            for suffix in suffixList {
                if (item.hasSuffix (suffix)) {
                    let name = (item as NSString).deletingPathExtension
                    let embeddedPlayableItem = EmbeddedPlayableItem (id:id, name:name, suffix: suffix)
                    let playable = Playable (playableItem: embeddedPlayableItem)
                    playableList.append (playable)
                    id += 1
                    break   // item with one of the suffix in suffixList found. Break out of the suffix loop. Go to next item
                }
            }
        }
    }
    
    return playableList
}

private func extractMusicItemsFromUserLibrary () -> [Playable] {
    var playableList = [Playable] ()
    
    do {
        // let songs = MPMediaQuery.songs ()
        let songs = MPMediaQuery ()
        // A collection of MPMediaItem instances (https://developer.apple.com/documentation/mediaplayer/mpmediaitem)
        let items = songs.items
        
        if items == nil {
            print ("No songs founds on device")
            return playableList
        }

        var id = 0
        for item in items! {
            let name = item.title
            let userLibraryPlayableItem = UserLibraryPlayableItem (id:id, name:name!, mediaItem: item)
            let playable = Playable (playableItem: userLibraryPlayableItem)
            playableList.append (playable)
            id += 1
        }
    }
    return playableList
}
