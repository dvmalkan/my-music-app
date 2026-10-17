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
    guard let allFolder = Bundle.main.resourcePath else {
        fatalError ("Cannot get resource path for simulator")
    }
    
    let allPlaylist = try loadAllPlaylistFromGivenFolder (allFolder: allFolder, playlistDb: playlistDb)
#elseif os(iOS)
    AppLog.info ("iOS User Library")
    let allPlaylist = try loadAllFromUserLibraryAndDocumentsPath (playlistDb: playlistDb, settings: settings)
    if let settings, settings.loadSampleDataset {
        if let sampleDatasetFolder = Bundle.main.resourcePath {
            let sampleDatasetPlaylist = try loadPlaylistFromGivenFolder (folderPath: sampleDatasetFolder, playlistDb: playlistDb)
            allPlaylist.add (childPlaylist: sampleDatasetPlaylist)
        } else {
            AppLog.error ("Cannot get resource path for sample dataset")
        }
    }
#elseif os(macOS)
    AppLog.info ("MacOS Library")
    let allFolder = Bundle.main.resourcePath
    let allPlaylist = try loadAllPlaylistFromGivenFolder (allFolder: allFolder, playlistDb: playlistDb)
#endif
    
    allPlaylist.set (persistentID: ALL_PLAYLIST_ID)
    allPlaylist.set (imageName: "music.note.list")
    return allPlaylist
}

@available(iOS 15.0, *)
private func authorizationHandler (status: MPMediaLibraryAuthorizationStatus) {
    if status != .authorized {
        AppLog.error ("Media library authorization failed")
    }
}

// Get all music items that are stored on the device's user library.
@available(iOS 15, *)
private func loadFromUserLibrary (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings?) -> [Playable] {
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
            playableItem = MediaAudioPlayableItem (playableKey:playableKey, mediaItem: mediaItem, playlistDb: playlistDb)
                
#else
            let playableKey = PlayableKey (mediaItem: mediaItem)
            if let url = mediaItem.value (forProperty: MPMediaItemPropertyAssetURL) as? URL {
                playableItem = MediaAudioPlayableItem (playableKey:playableKey, mediaItem: mediaItem, url: url, playlistDb: playlistDb)
            } else {
                playableItem = MediaControllerPlayableItem (playableKey: playableKey,mediaItem: mediaItem, playlistDb: playlistDb)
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

private func loadAllFromUserLibraryAndDocumentsPath (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings?) throws -> CompoundPlaylist {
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
private func loadPlaylistFromGivenFolder (folderPath: String, playlistDb: PlaylistDb? = nil) throws -> FolderPlaylist {
    let folderURL = URL (fileURLWithPath: folderPath)
    let folderPlaylist = try FolderPlaylist (url: folderURL, playlistDb: playlistDb, name: SAMPLE_PLAYLIST_NAME, description: SAMPLE_PLAYLIST_DESCRIPTION)
    return folderPlaylist
}

private func loadAllPlaylistFromGivenFolder (allFolder: String, playlistDb: PlaylistDb? = nil) throws -> CompoundPlaylist {
    let embeddedFolderPlaylist = try loadPlaylistFromGivenFolder (folderPath: allFolder, playlistDb: playlistDb)

    let allPlaylist = try CompoundPlaylist (name: ALL_PLAYLIST_NAME, description: ALL_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false)
    allPlaylist.add (childPlaylist: embeddedFolderPlaylist)
    
    let localFolderURL = AppFilesAndFolders.shared.audioFolderURL
    let localFolderPlaylist = try FolderPlaylist (url: localFolderURL, playlistDb: playlistDb, name: LOCAL_PLAYLIST_NAME, description: LOCAL_PLAYLIST_DESCRIPTION)
        
    allPlaylist.add (childPlaylist: localFolderPlaylist)

    allPlaylist.refreshPlayables ()
    return allPlaylist
}

