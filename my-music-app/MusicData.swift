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
    static var embeddedPlayableList: [Playable]?
#else
    static var embeddedPlayableList: [Playable]?
    static var userLibraryPlayableList: [Playable]?
#endif
    
    static func setup () {
#if targetEnvironment(simulator)
        embeddedPlayableList = extractMusicItemsFromSimulatorResourceBundle ()
#else
        embeddedPlayableList = extractMusicItemsFromSimulatorResourceBundle ()
        userLibraryPlayableList = extractMusicItemsFromUserLibrary ()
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
                    var type = PlayableType.mp3
                    if suffix == "m4a" { type = PlayableType.mp4 }
                    let name = (item as NSString).deletingPathExtension
                    let embeddedPlayableItem = EmbeddedPlayableItem (type: type, id:id, name:name, suffix: suffix)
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
        let mediaType = item.mediaType
        if (mediaType != MPMediaType.music) { // Can use anyAudio too .. for later when we support podcasts, etc.
            continue
        }
        
        let name = item.title
        let userLibraryPlayableItem = UserLibraryPlayableItem (type: PlayableType.mp3, id:id, name:name!, mediaItem: item)
        let playable = Playable (playableItem: userLibraryPlayableItem)
        playableList.append (playable)
        id += 1
    }
    return playableList
}
