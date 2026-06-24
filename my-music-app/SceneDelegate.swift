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
    
    func scene (_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {
        importAllURLs (urlContexts: urlContexts)
    }
    
    // This delegate function is called on cold launch
    func scene (_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        importAllURLs (urlContexts: connectionOptions.urlContexts)
    }

    private func importAllURLs (urlContexts: Set<UIOpenURLContext>) {
        AppLog.info("openURLContexts count: \(urlContexts.count)")
        urlContexts.forEach { AppLog.info("Context URL: \($0.url)") }
        
        var newURLs: [URL] = []
        for context in urlContexts {
            let url = context.url
            AppLog.info ("Received shared file: \(url)")
            if let newURL =  importURL (url: context.url) {
                newURLs.append (newURL)
            }
        }
        
        if newURLs.count > 0 {
            let playlistManager = PlaylistManager.shared ()
            if let sharedPlaylist = playlistManager.sharedPlaylist {
                sharedPlaylist.refreshOnChange (newURLs: newURLs, propagateChange: true)
            }
        }
    }
} // SceneDelegate

    
// Return destination URL, if import is successful, else nil
private func importURL (url: URL) -> URL? {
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
        return destinationURL
    } catch {
        AppLog.error ("Error accepting file: \(error.localizedDescription)")
        return nil
    }
}

