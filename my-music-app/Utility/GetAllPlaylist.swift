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
    let playlist = loadAllFileURLPlaylistFromPath (path: path!)
#elseif os(iOS)
    print ("iOS User Library")
    let playlist = loadAllMediaPlaylistFromUserLibrary ()
#elseif os(macOS)
    print ("MacOS Library")
    let path = Bundle.main.resourcePath
    let playlist = loadAllFileURLPlaylistFromPath (path: path!)
#endif
    
    return playlist
}
