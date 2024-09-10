//
//  MusicData.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import Foundation

@Observable
class MusicData {
    var musicList: [MusicFile] = loadListFromAppBundle ()
}

let suffixList = ["m4a", "mp3"]

func extractMusicFilesFromSimulatorResourceBundle () -> [MusicFile] {
    var musicList = [MusicFile] ()
    
    let fm = FileManager.default
    let path = Bundle.main.resourcePath!
    
    do {
        let items = try! fm.contentsOfDirectory(atPath: path)
        
        var id = 0
        for item in items {
            for suffix in suffixList {
                if (item.hasSuffix (suffix)) {
                    let name = (item as NSString).deletingPathExtension
                    let musicFile = MusicFile (id:id, name:name, suffix: suffix)
                    musicList.append (musicFile)
                    print ("**** Found \(item)")
                    id += 1
                    break   // item with one of the suffix in suffixList found. Break out of the suffix loop. Go to next item
                }
            }
        }
    }
    
    return musicList
}

func loadListFromAppBundle () -> [MusicFile] {
    
#if targetEnvironment(simulator)
    print ("Running in simulator")
    return extractMusicFilesFromSimulatorResourceBundle ()
    
#else
    print ("Running on device")
#endif
}
