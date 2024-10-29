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
    let path = Bundle.main.resourcePath
    let playlist = extractMusicItemsFromPath (path: path!)
#else
    print ("User Library")
    let playlist = extractMusicItemsFromUserLibrary ()
#endif
    
    Task {
        await playlist.loadMetadata ()
    }
    return playlist
}
