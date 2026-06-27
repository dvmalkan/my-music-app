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
        
        let destinationFolderURL = AppFilesAndFolders.shared.audioFolderURL
        
        var newURLs: [URL] = []
        for context in urlContexts {
            let sourceURL = context.url
            AppLog.info ("Received shared file: \(sourceURL)")
            
            if let newURL = FolderPlaylist.importURL (sourceURL: sourceURL, destinationFolderURL: destinationFolderURL) {
                newURLs.append (newURL)
            }
        }
        
        if newURLs.count > 0 {
            let playlistManager = PlaylistManager.shared ()
            if let localPlaylist = playlistManager.localPlaylist {
                localPlaylist.refreshOnChange (newURLs: newURLs, propagateChange: true)
            }
        }
    }
} // SceneDelegate


