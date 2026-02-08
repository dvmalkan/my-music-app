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

func getAllPlaylist (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings? = nil) -> StaticPlaylist {
#if targetEnvironment(simulator)
    settings?.logInfo ("Simulator Resource Bundle")
    let path = Bundle.main.resourcePath
    let playlist = loadAllFileURLPlaylistFromPath (path: path!, playlistDb: playlistDb)
#elseif os(iOS)
    settings?.logInfo ("iOS User Library")
    let playlist = loadAllMediaPlaylistFromUserLibrary (playlistDb: playlistDb, settings: settings)
#elseif os(macOS)
    settings?.logInfo ("MacOS Library")
    let path = Bundle.main.resourcePath
    let playlist = loadAllFileURLPlaylistFromPath (path: path, playlistDb: playlistDb!)
#endif
    
    playlist.set (persistentID: ALL_USER_PLAYLIST_ID)
    playlist.set (imageName: "music.note.list")
    return playlist
}
