//
//  Playlist.swift
//  my-music-app
//
//  Created by Deepak Malkan on 10/3/24.
//

import Foundation
import SwiftUI

/// Base class. A Playlist has a name and an array of Playable instances. There are two types of Playlists.
/// The first is a traditional Playlist which is a static array of 0 or more Playables.
/// The second is a dynamic Playlist which is specified by a Filter (SetExpression) which on evaluation generates an array of 0 or more Playables.
///  Each of these two types of Playlists can be saved on disk. The base class by itself cannot be saved on disk.
    class Playlist: Identifiable {
    var name: String
    let isReadOnly: Bool
    var playables: [Playable]?

    init (name: String, isReadOnly: Bool) {
        self.name = name
        self.isReadOnly = isReadOnly
    }
    
    init (name: String) {
        self.name = name
        self.isReadOnly = false
    }
        
    func getImage () -> Image? {
        return nil
    }
    
    func loadMetadata () async {
        guard let playables = self.playables else { return }
        for playable in playables {
            await playable.playableItem.loadMetadata ()
        }
    }
}

class StaticPlaylist: Playlist {
    
    override init (name: String) {
        super.init (name: name)
    }
    
    init (name: String, isReadOnly: Bool, playables: [Playable]) {
        super.init (name: name, isReadOnly: isReadOnly)
        
        self.playables = playables
    }
    
    func hasPlayable (playable: Playable) -> Bool {
        if self.playables == nil { return false }
        
        for currentPlayable in self.playables! {
            if currentPlayable.name == playable.name {
                return true
            }
        }
        return false
    }
    
    func addPlayable (playable: Playable) {
        if hasPlayable(playable: playable) { return }
        
        if self.playables == nil {
            self.playables = [Playable] ()
        }
        
        self.playables!.append (playable)
    }
    
    func removePlayable (playable: Playable) {
        if self.playables == nil {
            return
        }
        
        for index in 0..<self.playables!.count {
            if playables![index].name == playable.name {
                playables!.remove (at: index)
                return
            }
        }
    }
    
    static func getImage () -> Image {
        return Image (systemName: "music.note.list")
    }
    
    override func getImage () -> Image? {
        return StaticPlaylist.getImage ()
    }
}

class DynamicPlaylist: Playlist {
    var filterExpression: String?
    
    init (name: String, filterExpression: String?) {
        self.filterExpression = filterExpression
        
        super.init(name: name)
    }
    
    func setFilterExpression (filterExpression: String?) {
        self.filterExpression = filterExpression
    }
    
    func filter (playables: [Playable]?) -> [Playable]? {
        return nil
    }
    
    override func getImage () -> Image? {
        return Image (systemName: "camera.filters")
    }
}
