//
//  Metadata.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/16/24.
//

import Foundation
import AVKit

class Metadata {
    var metadataDict: [String:String]
    
    init (metadataDict: [String:String]) {
        self.metadataDict = metadataDict
    }
    
    static func load (playables: [Playable]) async {
        for playable in playables {
            await load (playableItem: playable.playableItem)
        }
    }
    
    static func load (playableItem: PlayableItem) async {
        guard let url = playableItem.url else {
            print ("URL for Metadata fail")
            return
        }
        
        if playableItem.metadata != nil {
            print ("Metadata already loaded for item: \(playableItem.name)")
            return
        }
        
        var metadataDict = [String: String] ()
        let asset = AVAsset (url: url)
        do {
            let assetMetadata = try await asset.load (.metadata)
            
            for item in assetMetadata {
                guard let identifier = item.identifier else {
                    print ("Cannot get identifier")
                    continue
                }
                let value = try await item.load (.value)
                metadataDict [identifier.rawValue] = (value as? NSString) as String?
            }
        }
        catch {
            print ("Asset.load/item.load threw error")
            return
        }
        
        playableItem.metadata = Metadata (metadataDict: metadataDict)
    }
    
    func printData () {
        print ("**** Printing data")
        for (identifier, value) in metadataDict {
            print("identifier: \(identifier) && value: \(value)")
        }
    }
}
