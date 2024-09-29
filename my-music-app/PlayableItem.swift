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
    let type: PlayableType
    let id: Int
    let name: String
    var metadata: Metadata?

    // URL is a readonly computed property, that sub-types are expected to implement
    var url: URL? {
       return nil
    }

    init (type: PlayableType, id: Int, name: String) {
        self.type = type
        self.id = id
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
    
    func getImage () -> Image {
        let defaultImageName = "waveform"
        
        guard let metadata = metadata else {
            print ("Image: \(self.name), default uiImage")
            return Image (systemName: defaultImageName)
        }
        
        guard let uiimage = metadata.uiimage else {
            print ("Image: \(self.name), default uiImage")
            return Image (systemName: defaultImageName)
        }
        
        print ("Image: \(self.name), found uiImage")
        return Image (uiImage: uiimage)
    }
    
    private func getMetadataProperty (property: PlayableProperty) -> String? {
        guard let metadata = metadata else { return nil }
        
        guard let propertyDataDict = PlayableType.getPlayablePropertyTagIdDict (playableType: type) else { return nil }
        guard let tagIdData = propertyDataDict[property] else { return nil }
        
        let data = metadata.getTag (tagId: tagIdData.tagId)
        print ("Property : \(self.name), property: \(property.rawValue) value: \(String(describing: data))")
        return data
    }
    

    func getProperty (property: PlayableProperty?) -> String? {
        guard let property = property else { return nil }
        
        switch self.type {
        case .mp3:
            return getMetadataProperty (property: property)
        case .mp4:
            return getMetadataProperty (property: property)
        default: // For MpMediaItem .. UserLibraryPlayableItem should override the implementation
            return nil
        }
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
