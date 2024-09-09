//
//  MusicFile.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import Foundation
import AVKit

struct MusicFile: Hashable, Codable, Identifiable {
    var id: Int
    var name: String
    var suffix: String
    
    func AudioPlayer () -> AVAudioPlayer? {
        let musicFileURL = Bundle.main.url (forResource: name, withExtension: suffix)
        if musicFileURL == nil {
            print ("Audio file not found")
            return nil
        }
        return try! AVAudioPlayer (contentsOf: musicFileURL!)
    }
    
    func printMetaData () {
        let musicFileURL = Bundle.main.url (forResource: name, withExtension: suffix)
        if musicFileURL == nil {
            print ("Metadata fail")
            return
        }
        
        let asset = AVAsset (url: musicFileURL!)
        let metadata = asset.metadata
        
        print ("**** Printing meta data")
        for item in metadata {
            print ("metadata item = \(item)")
        }
    }
}
