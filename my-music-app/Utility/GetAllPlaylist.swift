//
//  PlaylistData.swift
//  my-music-app
//
//  Created by Deepak Malkan on 10/3/24.
//

import Foundation
import MediaPlayer
import Playlist
import MyUtilLib

func getAllPlaylist () -> StaticPlaylist {
#if targetEnvironment(simulator)
    print ("Simulator Resource Bundle")
    let path = Bundle.main.resourcePath
    let playlist = extractMusicItemsFromPath (path: path!)
#else
    print ("User Library")
    let playlist = extractMusicItemsFromUserLibrary ()
#endif
    
    return playlist
}

// Load metadata in a concurrent task. For large playlists, the metadata can take a long time to load.
// By loading in a separate task, allows the UI to be responsive, while the metadata is being loaded.
// When the metadata is loaded, the calling function is sent an 'endLoadCallback', which in turn allows
// the UI to be reloaded (if so required).
// For now loadMetadata function call is not very relevant, since the UserLibraryPlayableItem overrides the load Metadata method
// to do nothing. But we keep it, should we need to use it in the future.
// But, the call to getDuration is relevant. This can also take time & so makes sense to get in a concurrent task.
func loadMetadataAsTask (_ playlist: StaticPlaylist, _ endLoadCallback: @escaping () -> Void) {
    Task {
        playlist.loadMetadata ()
        
        // Calculate & cache the duration of each playable in the playlist.
        playlist.getDuration ()
        
        // From: https://www.hackingwithswift.com/read/9/4/back-to-the-main-thread-dispatchqueuemain
        DispatchQueue.main.async {
            endLoadCallback ()
        }
    }
}
