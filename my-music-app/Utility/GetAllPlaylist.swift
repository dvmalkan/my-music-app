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
    AppLog.info ("Simulator Resource Bundle")
    let path = Bundle.main.resourcePath
    let playlist = loadFromPath (path: path!, playlistDb: playlistDb)
#elseif os(iOS)
    AppLog.info ("iOS User Library")
    let playlist = loadFromUserLibraryAndDocumentsPath (playlistDb: playlistDb, settings: settings)
#elseif os(macOS)
    settings?.logInfo ("MacOS Library")
    let path = Bundle.main.resourcePath
    let playlist = loadFromPath (path: path, playlistDb: playlistDb!)
#endif
    
    playlist.set (persistentID: ALL_USER_PLAYLIST_ID)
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
    var uniqueNames = Set<String> ()
    
    if let items {
        AppLog.info ("Got \(items.count) songs")
        
        var numDuplicates = 0
        for item in items {
            let mediaType = item.mediaType
            if (mediaType != MPMediaType.music) { // Can use anyAudio too .. for later when we support podcasts, etc.
                continue
            }
            
            if var name = item.title {
                if !loadDuplicatePlayables && uniqueNames.contains (name) {
                    numDuplicates += 1
                    continue
                }
                var playableItem: PlayableItem?
                
                // Remove single and double quotes from title. They can potentially create confusion when storing in sqlite db
                name = name.removeCharacters (from: "'\"")
#if os(macOS)
                playableItem = MediaAudioPlayableItem (name:name, mediaItem: item, playlistDb: playlistDb)
#else
                let isDRM = MediaControllerPlayableItem.isDRM (mediaItem: item)
                if isDRM {
                    if loadAppleMusic {
                        playableItem = MediaControllerPlayableItem (name:name, playlistDb: playlistDb, mediaItem: item)
                    } else {
                        AppLog.info ("Did not load item with DRM: \(name)")
                    }
                } else {
                    playableItem = MediaAudioPlayableItem (name:name, mediaItem: item, playlistDb: playlistDb)
                }
#endif
                if let playableItem {
                    let playable = Playable (playableItem: playableItem)
                    playables.append (playable)
                    uniqueNames.insert (name)
                }
            }
        }
        
        if !loadDuplicatePlayables {
            AppLog.info ("Got \(numDuplicates) duplicate songs")
        }
    }

    return playables
}

@available(iOS 15.0, *)
@available(macOS 12, *)
private func loadFromPath (pathURL: URL, playlistDb: PlaylistDb?) -> [Playable] {
    var playables = [Playable] ()
    let suffixList = ["mp3", "m4a", "wav", "aac"]
    
    do {
        let fileManager = FileManager.default
        if let enumerator = fileManager.enumerator (at: pathURL,
            includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            for case let fileURL as URL in enumerator {
                let fileString = fileURL.absoluteString
                do {
                    let fileAttributes = try fileURL.resourceValues (forKeys:[.isRegularFileKey])
                    if fileAttributes.isRegularFile! {
                        for suffix in suffixList {
                            if (fileString.hasSuffix (suffix)) {
                                let name = fileURL.deletingPathExtension ().lastPathComponent // This preserves Unicode
                                                                           
                                let playableItem = FileURLPlayableItem (name:name, fileURL: fileURL, playlistDb: playlistDb)
                                // let playableItem = MediaControllerPlayableItem (name:name, playlistDb: playlistDb)
                                let playable = Playable (playableItem: playableItem)
                                playables.append (playable)
                                
                                // item with one suffix in suffixList found. Break out of the suffix loop. Go to next item
                                break
                            }
                        }
                    }
                } catch {
                    print (error, fileURL)
                }
            }
        }
    }
    
    return playables
}

private func loadFromUserLibraryAndDocumentsPath (playlistDb: PlaylistDb? = nil, settings: PlaylistSettings? = nil) -> StaticPlaylist {
    let mediaPlayables = loadFromUserLibrary (playlistDb: playlistDb, settings: settings)
    
    let fileManager = FileManager.default
    let documentsURL = fileManager.urls (for: .documentDirectory, in: .userDomainMask).first!
    let audioURL = documentsURL.appendingPathComponent ("Audio")

    let documentPlayables = loadFromPath (pathURL: audioURL, playlistDb: playlistDb)
    
    let playables = mediaPlayables + documentPlayables
    
    return try! StaticPlaylist (name: ALL_USER_PLAYLIST_NAME, description: ALL_USER_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false, playables: playables)
}

@available(iOS 15.0, *)
@available(macOS 12, *)
private func loadFromPath (path: String, playlistDb: PlaylistDb? = nil) -> StaticPlaylist {
    let pathURL = URL (fileURLWithPath: path)
    let playables = loadFromPath (pathURL: pathURL, playlistDb: playlistDb)
    
    let allPlaylist = try! StaticPlaylist (name: ALL_EMBEDDED_PLAYLIST_NAME, description: ALL_EMBEDDED_PLAYLIST_DESCRIPTION, isReadOnly: true, canBeRenamed: false, canBeDeleted: false, playables: playables)
    return allPlaylist
}

