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

func loadListFromAppBundle () -> [MusicFile] {
    var musicList = [MusicFile] ()
    
    let fm = FileManager.default
    let path = Bundle.main.resourcePath!
    
    do {
        let items = try! fm.contentsOfDirectory(atPath: path)
        
        var id = 0
        for item in items {
            let suffix = "m4a"
            let name = (item as NSString).deletingPathExtension
            
            if (item.hasSuffix (suffix)) {
                print ("Create Music file for id = \(id), name = \(name)")
                let musicFile = MusicFile (id:id, name:name, suffix: suffix)
                musicList.append (musicFile)
                print ("**** Found \(item)")
                id += 1
            }
        }
    }
    return musicList
    
}
