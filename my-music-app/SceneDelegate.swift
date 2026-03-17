//
//  SceneDelegate.swift
//  my-music-app
//
//  Created by Deepak Malkan on 3/15/26.
//
import UIKit
import MyUtilLib
import Playlist

// This delegate is currently used when sharing an audio file to the app.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene (_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        importAllURLs (urlContexts: URLContexts)
    }
    
    // This delegate function is called on cold launch
    func scene (_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        importAllURLs (urlContexts: connectionOptions.urlContexts)
    }

    private func importAllURLs (urlContexts: Set<UIOpenURLContext>) {
        var importedAnyFile = false
        for context in urlContexts {
            let url = context.url
            AppLog.info ("Received shared file: \(url)")
            if importURL (url: context.url) {
                importedAnyFile = true
            }
        }
        
        if importedAnyFile {
            let playlistManager = PlaylistManager.shared ()
            if let sharedPlaylist = playlistManager.sharedPlaylist {
                sharedPlaylist.refresh (propagateChange: true)
            }
        }
    }
    
} // SceneDelegate
    
// Return true if import is successful, else false
private func importURL (url: URL) -> Bool {
    let fileManager = FileManager.default
    let audioFolderURL = AppFilesAndFolders.shared.audioFolderURL
    let destinationURL = audioFolderURL.appendingPathComponent (url.lastPathComponent)

    do {
        // Remove existing file if it exists
        try fileManager.removeItem (at: destinationURL)
    } catch {
        // No existing file found or error removing existing file.
        // Nothing to do .. 
    }

    
    // Copy the file to the Documents directory
    do {
        do {
            // If source file may already be inside sandbox
            try FileManager.default.moveItem (at: url, to: destinationURL)
        } catch {
            // If move fails, then copy
            try FileManager.default.copyItem (at: url, to: destinationURL)
        }
        
        AppLog.info ("Audio file successfully acquired by \(destinationURL)")
        return true
    } catch {
        AppLog.error ("Error accepting file: \(error.localizedDescription)")
        return false
    }
}
