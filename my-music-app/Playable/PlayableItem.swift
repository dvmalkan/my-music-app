//
//  PlayableItem.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/16/24.
//
/*

import Foundation
import SwiftUI
import AVKit

/// A base class that represents a music/audio item
class PlayableItem : Hashable, Identifiable {
    let id: Int
    let name: String
    var metadataFormat: MetadataFormat?
    var metadata: Metadata?

    // URL is a readonly computed property, that sub-types are expected to implement
    var url: URL? {
       return nil
    }

    init (id: Int, name: String) {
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
    
    func getDefaultImage () -> Image {
        return Image (systemName: "waveform")
    }
    
    func getImage () -> Image {
        guard let metadata = metadata else { return getDefaultImage () }
        guard let uiimage = metadata.uiimage else { return getDefaultImage () }
        
        return Image (uiImage: uiimage)
    }
    
    private func getMetadataProperty (property: PlayableProperty) -> String? {
        guard let metadataFormat = metadataFormat else { return nil }
        guard let metadata = metadata else { return nil }
        
        guard let propertyDataDict = MetadataFormat.getPlayablePropertyTagIdDict (format: metadataFormat) else { return nil }
        guard let tagIdData = propertyDataDict[property] else { return nil }
        
        let data = metadata.getTag (tagId: tagIdData.tagId)
        return data
    }
    

    func getProperty (property: PlayableProperty?) -> String? {
        guard let property = property else { return nil }
        
        return getMetadataProperty (property: property)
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
            let formats = try await asset.load (.availableMetadataFormats)
            if formats.count <= 0 {
                print ("No metadataformat for \(self.name)")
                return
            }
            // Even though the formats array implies that there can be multiple data formats, we pick the first one found
            // Generally formats.count is = 1. But sometimes, it is = 2. This case needs more work. For now, we pick the first
            // format that we recognize & support.
            var formatFound = false
            for format in formats {
                switch format {
                case AVMetadataFormat.id3Metadata:
                    self.metadataFormat = MetadataFormat.mp3
                    formatFound = true
                case AVMetadataFormat.iTunesMetadata:
                    self.metadataFormat = MetadataFormat.mp4
                    formatFound = true
                default:
                    print ("Unsupported metadataformat \(format) for \(self.name)")
                }
                if formatFound { break }
            }
            if !formatFound {
                print ("Did not find a recognized metadataformat \(self.name)")
                return
            }
            
            let assetMetadata = try await asset.load (.metadata)
            
            for item in assetMetadata {
                guard let identifier = item.identifier else {
                    print ("Cannot get identifier")
                    continue
                }
                
                let value = try await item.load (.value)
                
                // Load image data, if identifier is of type image
                if metadataFormat == MetadataFormat.mp3 && identifier.rawValue == "id3/APIC" {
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

*/
