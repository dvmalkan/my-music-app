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

func getAllPlaylist (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings? = nil) throws -> Playlist {
#if targetEnvironment(simulator)
    AppLog.info ("Simulator Resource Bundle")
    let allFolder = Bundle.main.resourcePath
    let allPlaylist = try loadAllFromGivenFolder (allFolder: allFolder!, playlistDb: playlistDb)
#elseif os(iOS)
    AppLog.info ("iOS User Library")
    let allPlaylist = try loadAllFromUserLibraryAndDocumentsPath (playlistDb: playlistDb, settings: settings)
#elseif os(macOS)
    AppLog.logInfo ("MacOS Library")
    let allFolder = Bundle.main.resourcePath
    let allPlaylist = try loadAllFromGivenFolder (allFolder: allFolder, playlistDb: playlistDb!)
#endif
    
    allPlaylist.set (persistentID: ALL_PLAYLIST_ID)
    allPlaylist.set (imageName: "music.note.list")
    return allPlaylist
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

    let mediaSongs = MPMediaQuery.songs ()
    // A collection of MPMediaItem instances (https://developer.apple.com/documentation/mediaplayer/mpmediaitem)
    let mediaItems = mediaSongs.items
    
    guard let mediaItems else  { return playables }

    AppLog.info ("Got \(mediaItems.count) songs")
        
    var uniqueNames = Set<String> ()
    var numDuplicates = 0
    for mediaItem in mediaItems {
        if mediaItem.isCloudItem {
            // If a cloud item, it means that the item hasn't been downloaded.
            // For now we do not support streaming, even though it should just work
            continue
        }
        
        if let title = mediaItem.title {
            let mediaType = mediaItem.mediaType
            if (mediaType != MPMediaType.music) {
                // Can use anyAudio too .. for now we do not support podcasts, etc.
                AppLog.info ("Did not load item of mediaType: \(mediaType) for \(title)")
                continue
            }
            
            // TBD: Consider to check duplicates based on hash-code
            if !loadDuplicatePlayables && uniqueNames.contains (title) {
                numDuplicates += 1
                continue
            }
            var playableItem: PlayableItem?
            
#if os(macOS)
            let playableKey = PlayableKey (primaryID: title, itemType: USER_ITEM_TYPE)
            playableItem = MediaAudioPlayableItem (playableKey:playableKey, mediaItem: item, playlistDb: playlistDb)
                
#else
            let playableKey = PlayableKey (mediaItem: mediaItem)
            let isDRM = MediaControllerPlayableItem.isDRM (mediaItem: mediaItem)
            if isDRM {
                if loadAppleMusic {
                    playableItem = MediaControllerPlayableItem (playableKey: playableKey,mediaItem: mediaItem, playlistDb: playlistDb)
                    // AppLog.info ("Created MediaControllerPlayableItem: \(name)")
                } else {
                    AppLog.info ("Did not load item with DRM: \(title)")
                }
            } else {
                playableItem = MediaAudioPlayableItem (playableKey:playableKey, mediaItem: mediaItem, playlistDb: playlistDb)
                // AppLog.info ("Created MediaAudioPlayableItem: \(name)")
            }
#endif
            if let playableItem {
                let playable = Playable (playableItem: playableItem)
                playables.append (playable)
                uniqueNames.insert (title)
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

private func loadAllFromUserLibraryAndDocumentsPath (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings? = nil) throws -> CompoundPlaylist {
    let libraryPlayables = loadFromUserLibrary (playlistDb: playlistDb, settings: settings)
    let libraryPlaylist = try StaticPlaylist (name: ALL_LIBRARY_PLAYLIST_NAME, description: ALL_LIBRARY_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false, playables: libraryPlayables)

    let allPlaylist = try CompoundPlaylist (name: ALL_PLAYLIST_NAME, description: ALL_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false)
    allPlaylist.add (childPlaylist: libraryPlaylist)

    let folderURL = AppFilesAndFolders.shared.audioFolderURL
    let folderPlaylist = try FolderPlaylist (url: folderURL, playlistDb: playlistDb, name: LOCAL_PLAYLIST_NAME, description: LOCAL_PLAYLIST_DESCRIPTION)
        
    allPlaylist.add (childPlaylist: folderPlaylist)
        
    allPlaylist.refreshPlayables ()
    return allPlaylist
}

@available(iOS 15.0, *)
@available(macOS 12, *)
/*
private func loadFromGivenFolderOld (folder: String, playlistDb: PlaylistDb? = nil) -> StaticPlaylist {
    let folderURL = URL (fileURLWithPath: folder)
    let playables = FolderPlaylist.loadFromURL (folderURL: folderURL, playlistDb: playlistDb)
    
    let allPlaylist = try StaticPlaylist (name: ALL_EMBEDDED_PLAYLIST_NAME, description: ALL_EMBEDDED_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false, playables: playables)
    return allPlaylist
}
 */

private func loadAllFromGivenFolder (allFolder: String, playlistDb: PlaylistDb? = nil) throws -> CompoundPlaylist {
    let allFolderURL = URL (fileURLWithPath: allFolder)
    let allFolderPlaylist = try FolderPlaylist (url: allFolderURL, playlistDb: playlistDb, name: ALL_EMBEDDED_PLAYLIST_NAME, description: ALL_EMBEDDED_PLAYLIST_DESCRIPTION)

    let allPlaylist = try CompoundPlaylist (name: ALL_PLAYLIST_NAME, description: ALL_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false)
    allPlaylist.add (childPlaylist: allFolderPlaylist)
    
    let localFolderURL = AppFilesAndFolders.shared.audioFolderURL
    let localFolderPlaylist = try FolderPlaylist (url: localFolderURL, playlistDb: playlistDb, name: LOCAL_PLAYLIST_NAME, description: LOCAL_PLAYLIST_DESCRIPTION)
        
    allPlaylist.add (childPlaylist: localFolderPlaylist)

    allPlaylist.refreshPlayables ()
    return allPlaylist
}

