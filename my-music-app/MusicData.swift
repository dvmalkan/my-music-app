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
    var musicList: [MusicItem] = loadListFromAppBundle ()
}

let suffixList = ["m4a", "mp3"]

func extractMusicItemsFromSimulatorResourceBundle () -> [MusicItem] {
    var musicList = [MusicItem] ()
    
    let fm = FileManager.default
    let path = Bundle.main.resourcePath!
    
    do {
        let items = try! fm.contentsOfDirectory(atPath: path)
        
        var id = 0
        for item in items {
            for suffix in suffixList {
                if (item.hasSuffix (suffix)) {
                    let name = (item as NSString).deletingPathExtension
                    let musicItem = MusicItem (id:id, name:name, suffix: suffix)
                    musicList.append (musicItem)
                    print ("**** Found \(item)")
                    id += 1
                    break   // item with one of the suffix in suffixList found. Break out of the suffix loop. Go to next item
                }
            }
        }
    }
    
    return musicList
}

func extractMusicItemsFromUserLibrary () -> [MusicItem] {
    var musicList = [MusicItem] ()
    
    do {
        let items = MPMediaQuery.songs ().items

        var id = 0
        for item in items! {
            print ("Found item \(item)")
            let name = item.title
            let musicItem = MusicItem (id:id, name:name!, suffix: "")
            musicList.append (musicItem)
            print ("**** Found \(item)")
            id += 1
        }
    }
    return musicList
}

func loadListFromAppBundle () -> [MusicItem] {
    
#if targetEnvironment(simulator)
    print ("Running in simulator")
    return extractMusicItemsFromSimulatorResourceBundle ()
    
#else
    print ("Running on device")
    return extractMusicItemsFromUserLibrary ()
#endif
}
