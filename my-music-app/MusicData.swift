//
//  MusicData.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import Foundation
import MediaPlayer

@Observable
class MusicData {
    static let s_musicData = MusicData ()
    
    var playableList: [PlayableItem]
    
    private init () {
        playableList = loadListFromAppBundle ()
    }
    
    static func get () -> MusicData {
        return s_musicData
    }
}

let suffixList = ["m4a", "mp3"]

func extractMusicItemsFromSimulatorResourceBundle () -> [PlayableItem] {
    var playableList = [PlayableItem] ()
    
    let fm = FileManager.default
    let path = Bundle.main.resourcePath!
    
    do {
        let items = try! fm.contentsOfDirectory (atPath: path)
        
        var id = 0
        for item in items {
            for suffix in suffixList {
                if (item.hasSuffix (suffix)) {
                    let name = (item as NSString).deletingPathExtension
                    let playableItem = AudioPlayable (id:id, name:name, suffix: suffix)
                    playableList.append (playableItem)
                    print ("**** Found \(item)")
                    id += 1
                    break   // item with one of the suffix in suffixList found. Break out of the suffix loop. Go to next item
                }
            }
        }
    }
    
    return playableList
}

func extractMusicItemsFromUserLibrary () -> [PlayableItem] {
    var playableList = [PlayableItem] ()
    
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
            let mediaPlayable = MediaPlayable (id:id, name:name!, mediaItem: item)
            playableList.append (mediaPlayable)
            id += 1
        }
    }
    return playableList
}

func loadListFromAppBundle () -> [PlayableItem] {
    
#if targetEnvironment(simulator)
    print ("Running in simulator")
    return extractMusicItemsFromSimulatorResourceBundle ()
    
#else
    print ("Running on device")
    return extractMusicItemsFromUserLibrary ()
#endif
}
