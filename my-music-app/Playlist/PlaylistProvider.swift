//
//  PlaylistData.swift
//  my-music-app
//
//  Created by Deepak Malkan on 10/3/24.
//

import Foundation
import MediaPlayer
import SetExpression
import MyUtilLib
import Playlist

func getAllPlaylist () -> StaticPlaylist {
#if targetEnvironment(simulator)
    print ("Simulator Resource Bundle")
    let playlist = extractMusicItemsFromSimulatorResourceBundle ()
#else
    print ("User Library")
    let playlist = extractMusicItemsFromUserLibrary ()
#endif
    
    Task {
        await playlist.loadMetadata ()
    }
    return playlist
}

/*
class PlaylistProvider: ObservableObject {
    static var singleton = PlaylistProvider ()
    static var allPlaylist: StaticPlaylist?
    
    private var playlistDict = [String: Playlist] ()
    
    static func get () -> PlaylistProvider {
        return singleton
    }
    
    func addPlaylist (playlist: Playlist) throws {
        if playlistDict[caseInsensitive: playlist.name] != nil {
            throw ErrorPlaylistCreate.AlreadyExists ("Playlist \(playlist.name) already exists")
        }
        
        playlistDict[playlist.name] = playlist
        
        objectWillChange.send ()
    }
    
    func removePlaylist (playlist: Playlist?) {
        guard let playlist = playlist else { return }
        playlistDict.removeValue (forKey: playlist.name)
    }
    
    func getPlaylists (filterText: String) -> [Playlist] {
        var allPlaylists = [Playlist] ()
        
        for playlist in playlistDict.values {
            playlist.selectionId = nil
            allPlaylists.append (playlist)
        }
        
        let processor = SetExpressionProcessor (inputExpression: filterText)
        let filterPlaylists = allPlaylists.filter {
            let (result, _) = try! processor.evaluate(setElement: $0)
            return result
        }
        
        var selectionId = 0
        for playlist in filterPlaylists {
            playlist.selectionId = selectionId
            selectionId += 1
        }
        
        return filterPlaylists
    }
    
    func getPlaylist (selectionId: Int) -> Playlist? {
        for playlist in playlistDict.values {
            if playlist.selectionId != nil {
                if playlist.selectionId == selectionId {
                    return playlist
                }
            }
        }
        return nil
    }
}

    private func extractMusicItemsFromSimulatorResourceBundle () -> StaticPlaylist {
        let suffixList = ["m4a", "mp3"]
        var playableList = [Playable] ()
        
        let fm = FileManager.default
        let path = Bundle.main.resourcePath!
        
        do {
            let items = try! fm.contentsOfDirectory (atPath: path)
            
            var id = 0
            for item in items {
                for suffix in suffixList {
                    if (item.hasSuffix (suffix)) {
                        let name = (item as NSString).deletingPathExtension
                        let embeddedPlayableItem = EmbeddedPlayableItem (id:id, name:name, suffix: suffix)
                        let playable = Playable (playableItem: embeddedPlayableItem)
                        playableList.append (playable)
                        id += 1
                        break   // item with one of the suffix in suffixList found. Break out of the suffix loop. Go to next item
                    }
                }
            }
        }
        
        return StaticPlaylist (name: "All", isReadOnly: true, playables: playableList)
    }
 */

    private func extractMusicItemsFromSimulatorResourceBundle () -> StaticPlaylist {
        let path = Bundle.main.resourcePath
        return extractMusicItemsFromPath (path: path!)
    }
    
    private func extractMusicItemsFromUserLibrary () -> StaticPlaylist {
        var playableList = [Playable] ()
        
        // let songs = MPMediaQuery.songs ()
        let songs = MPMediaQuery ()
        // A collection of MPMediaItem instances (https://developer.apple.com/documentation/mediaplayer/mpmediaitem)
        let items = songs.items
        
        if items == nil {
            print ("No songs founds on device")
            return StaticPlaylist (name: "All", isReadOnly: true, playables: playableList)

        }

        var id = 0
        for item in items! {
            let mediaType = item.mediaType
            if (mediaType != MPMediaType.music) { // Can use anyAudio too .. for later when we support podcasts, etc.
                continue
            }
            
            let name = item.title
            let userLibraryPlayableItem = UserLibraryPlayableItem (id:id, name:name!, mediaItem: item)
            let playable = Playable (playableItem: userLibraryPlayableItem)
            playableList.append (playable)
            id += 1
        }
        return StaticPlaylist (name: "All", isReadOnly: true, playables: playableList)
    }
