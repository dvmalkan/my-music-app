//
//  PlayableItem.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/16/24.
//

import Foundation
import SwiftUI
import AVKit

/// A base class that represents a music/audio item
class PlayableItem : Hashable, Identifiable {
    let id: Int
    let name: String
    var metadata: Metadata?

    // URL is a readonly computed property, that sub-types are expected to implement
    var url: URL? {
       return nil
    }

    init (id idIn: Int, name: String) {
        id = idIn
        self.name = name
    }
    
    // To conform with Equatable protocol
    static func == (lhs: PlayableItem, rhs: PlayableItem) -> Bool {
        return lhs.id == rhs.id
    }

    // To conform with Hashable protocol
    func hash (into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    func filter (searchText: String) -> Bool {
        return name.localizedCaseInsensitiveContains (searchText)
    }
    
    /*
    func getAlbum () -> String? {
        guard let metadata = metadata else {
            return nil
        }
        
        guard let name = metadata.metadataDict["id3/TALB"] else {
            return nil
        }
        
        return name
    }
     */
    
    func getImage () -> Image {
        let defaultImageName = "waveform"
        
        guard let metadata = metadata else {
            return Image (systemName: defaultImageName)
        }
        
        guard let uiimage = metadata.uiimage else {
            return Image (systemName: defaultImageName)
        }
        
        return Image (uiImage: uiimage)
    }
    
    func getProperty (property: PlayableProperty?) -> String? {
        guard let property = property else { return nil }
        guard let metadata = metadata else { return nil }
        guard let propertyData = PlayablePropertyDict[property] else { return nil }
        
        return metadata.getTag (tagId: propertyData.tagId)
    }
    
    func loadMetadata () async {
        guard let url = self.url else {
            print ("URL for Metadata fail")
            return
        }
        
        if self.metadata != nil {
            print ("Metadata already loaded for item: \(self.name)")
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
        
        self.metadata = Metadata (metadataDict: metadataDict, uiimage: uiimage)
    }

    func printMetadata () {
        guard let metadata = self.metadata else {
            print ("MetadataDict not loaded for item \(self.name)")
            return
        }
            
        metadata.printData ()
    }
}
