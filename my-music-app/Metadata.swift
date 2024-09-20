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
    var uiimage: UIImage?
    
    init (metadataDict: [String:String], uiimage: UIImage?) {
        self.metadataDict = metadataDict
        self.uiimage = uiimage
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
        var uiimage: UIImage? = nil
        let asset = AVAsset (url: url)
        do {
            let assetMetadata = try await asset.load (.metadata)
            
            for item in assetMetadata {
                guard let identifier = item.identifier else {
                    print ("Cannot get identifier")
                    continue
                }
                
                let value = try await item.load (.value)
                if identifier.rawValue == "id3/APIC" {
                    guard let imageData = value as? Data else {
                        print ("Cannot extract image from metadata")
                        continue
                    }
                    uiimage = UIImage (data: imageData)
                    continue
                }
                
                metadataDict [identifier.rawValue] = (value as? NSString) as String?
            }
        }
        catch {
            print ("Asset.load/item.load threw error")
            return
        }
        
        playableItem.metadata = Metadata (metadataDict: metadataDict, uiimage: uiimage)
    }
    
    func printData () {
        print ("**** Printing data")
        for (identifier, value) in metadataDict {
            print("identifier: \(identifier) && value: \(value)")
        }
    }
}
