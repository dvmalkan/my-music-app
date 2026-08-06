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
        Task {
            await importAllURLs (urlContexts: urlContexts)
        }
    }
    
    // This delegate function is called on cold launch
    func scene (_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        Task {
            await importAllURLs (urlContexts: connectionOptions.urlContexts)
        }
    }

    private func importAllURLs (urlContexts: Set<UIOpenURLContext>) async {
        guard let appContext = my_music_appApp.appContext else { return }
        let actionContext = appContext.actionContext
        
        AppLog.info ("openURLContexts count: \(urlContexts.count)")
        urlContexts.forEach { AppLog.info ("Context URL: \($0.url)") }
        
        let playlistManager = appContext.playlistManager
        guard let localFolderPlaylist = playlistManager.localFolderPlaylist else { return }
        
        for context in urlContexts {
            let sourceURL = context.url
            AppLog.info ("Received shared file: \(sourceURL)")
            
            do {
                let action = ImportAudioFileAction (folderPlaylist: localFolderPlaylist, sourceURL: sourceURL)
                try await actionContext.actionManager.performAsync (action: action, actionContext: actionContext)
                NotificationCenter.default.post (name: .receivedSharedFile, object: nil)
            } catch {
                AppLog.error ("Audio file receive failed. For url: \(sourceURL). Error: \(error)")
            }
        }
    }
    
} // SceneDelegate

public extension Notification.Name {
    static let receivedSharedFile = Notification.Name ("receivedSharedFile")
}


