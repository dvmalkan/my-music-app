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

func getAllPlaylist (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings? = nil) -> Playlist {
#if targetEnvironment(simulator)
    AppLog.info ("Simulator Resource Bundle")
    let folder = Bundle.main.resourcePath
    let playlist = loadFromGivenFolder1 (folder: folder!, playlistDb: playlistDb)
#elseif os(iOS)
    AppLog.info ("iOS User Library")
    let playlist = loadFromUserLibraryAndDocumentsPath (playlistDb: playlistDb, settings: settings)
#elseif os(macOS)
    settings?.logInfo ("MacOS Library")
    let folder = Bundle.main.resourcePath
    let playlist = loadFromGivenFolder (folder: folder, playlistDb: playlistDb!)
#endif
    
    playlist.set (persistentID: ALL_PLAYLIST_ID)
    playlist.set (imageName: "music.note.list")
    return playlist
}

@available(iOS 15.0, *)
private func authorizationHandler (status: MPMediaLibraryAuthorizationStatus) {
    if status != .authorized {
        AppLog.info ("Media library authorization failed")
    }
}

// Get all music items that are stored on the device's user library.
@available(iOS 15, *)
private func loadFromUserLibrary (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings? = nil) -> [Playable] {
    let loadAppleMusic = settings?.loadAppleMusic ?? false
    let loadDuplicatePlayables = settings?.loadDuplicatePlayables ?? false
    
    var playables = [Playable] ()
    
    MPMediaLibrary.requestAuthorization (authorizationHandler)

    let songs = MPMediaQuery.songs ()
    // A collection of MPMediaItem instances (https://developer.apple.com/documentation/mediaplayer/mpmediaitem)
    let items = songs.items
    
    guard let items else  { return playables }

    AppLog.info ("Got \(items.count) songs")
        
    var uniqueNames = Set<String> ()
    var numDuplicates = 0
    for item in items {
        if item.isCloudItem {
            // If a cloud item, it means that the item hasn't been downloaded.
            // For now we do not support streaming, even though it should just work
            continue
        }
        
        let mediaType = item.mediaType
        if var name = Playable.getSimplifiedName (name: item.title) {
            if (mediaType != MPMediaType.music) {
                // Can use anyAudio too .. for now we do not support podcasts, etc.
                AppLog.info ("Did not load item of mediaType: \(mediaType) for \(name)")
                continue
            }
            
            if !loadDuplicatePlayables && uniqueNames.contains (name) {
                numDuplicates += 1
                continue
            }
            var playableItem: PlayableItem?
            
#if os(macOS)
            playableItem = MediaAudioPlayableItem (name:name, mediaItem: item, playlistDb: playlistDb)
#else
            let isDRM = MediaControllerPlayableItem.isDRM (mediaItem: item)
            if isDRM {
                if loadAppleMusic {
                    playableItem = MediaControllerPlayableItem (name:name, itemType: APPLE_MUSIC_ITEM_TYPE, mediaItem: item, playlistDb: playlistDb)
                    // AppLog.info ("Created MediaControllerPlayableItem: \(name)")
                } else {
                    AppLog.info ("Did not load item with DRM: \(name)")
                }
            } else {
                playableItem = MediaAudioPlayableItem (name:name, itemType: USER_ITEM_TYPE, mediaItem: item, playlistDb: playlistDb)
                // AppLog.info ("Created MediaAudioPlayableItem: \(name)")
            }
#endif
            if let playableItem {
                let playable = Playable (playableItem: playableItem)
                playables.append (playable)
                uniqueNames.insert (name)
            }
        }
        else {
            AppLog.info ("Found item with nil name")
        }
    } // for items
        
    if !loadDuplicatePlayables {
        AppLog.info ("Got \(numDuplicates) duplicate songs")
    }
    
    return playables
}

private func loadFromUserLibraryAndDocumentsPath (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings? = nil) -> CompoundPlaylist {
    let libraryPlayables = loadFromUserLibrary (playlistDb: playlistDb, settings: settings)
    let libraryPlaylist = try! StaticPlaylist (name: ALL_LIBRARY_PLAYLIST_NAME, description: ALL_LIBRARY_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false, playables: libraryPlayables)

    let allPlaylist = try! CompoundPlaylist (name: ALL_PLAYLIST_NAME, description: ALL_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false)
    allPlaylist.add (childPlaylist: libraryPlaylist)

    if let playlistDb {
        let folderURL = AppFilesAndFolders.shared.audioFolderURL
        let folderPlaylist = try! FolderPlaylist (url: folderURL, playlistDb: playlistDb, name: ALL_SHARED_PLAYLIST_NAME, description: ALL_SHARED_PLAYLIST_DESCRIPTION)
        
        allPlaylist.add (childPlaylist: folderPlaylist)
    }
        
    allPlaylist.refreshPlayables ()
    return allPlaylist
}

@available(iOS 15.0, *)
@available(macOS 12, *)
private func loadFromGivenFolder (folder: String, playlistDb: PlaylistDb? = nil) -> StaticPlaylist {
    let folderURL = URL (fileURLWithPath: folder)
    let playables = FolderPlaylist.loadFromURL (folderURL: folderURL, playlistDb: playlistDb)
    
    let allPlaylist = try! StaticPlaylist (name: ALL_EMBEDDED_PLAYLIST_NAME, description: ALL_EMBEDDED_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false, playables: playables)
    return allPlaylist
}

private func loadFromGivenFolder1 (folder: String, playlistDb: PlaylistDb? = nil) -> CompoundPlaylist {
    let folderURL = URL (fileURLWithPath: folder)
    let playables = FolderPlaylist.loadFromURL (folderURL: folderURL, playlistDb: playlistDb)
    let staticPlaylist = try! StaticPlaylist (name: ALL_EMBEDDED_PLAYLIST_NAME, description: ALL_EMBEDDED_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false, playables: playables)
    
    let allPlaylist = try! CompoundPlaylist (name: ALL_PLAYLIST_NAME, description: ALL_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false)
    allPlaylist.add (childPlaylist: staticPlaylist)

    allPlaylist.refreshPlayables ()
    return allPlaylist
}

