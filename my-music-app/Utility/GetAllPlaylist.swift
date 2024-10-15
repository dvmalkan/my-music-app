//
//  PlaylistData.swift
//  my-music-app
//
//  Created by Deepak Malkan on 10/3/24.
//

import Foundation
import MediaPlayer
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

    private func extractMusicItemsFromSimulatorResourceBundle () -> StaticPlaylist {
        let path = Bundle.main.resourcePath
        return extractMusicItemsFromPath (path: path!)
    }
    
/*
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
 */
