//
//  SceneDelegate.swift
//  my-music-app
//
//  Created by Deepak Malkan on 3/15/26.
//
import UIKit
import MyUtilLib

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene (_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {

        guard let url = URLContexts.first?.url else { return }

        AppLog.info ("YoPlay received shared file: \(url)")
        importAudioFile (url: url)
    }
}

private func importAudioFile (url: URL) {
    let fileManager = FileManager.default
    let audioFolderURL = AppFilesAndFolders.shared.audioFolderURL
    let destinationURL = audioFolderURL.appendingPathComponent (url.lastPathComponent)

    do {
        // Remove existing file if it exists
        try fileManager.removeItem (at: destinationURL)
    } catch {
        AppLog.error ("No existing file found or error removing existing file.")
    }

    // Copy the file to the Documents directory
    do {
        try fileManager.copyItem (at: url, to: destinationURL)
        AppLog.info ("Audio file successfully copied to \(destinationURL)")
    } catch {
        AppLog.error ("Error copying file: \(error.localizedDescription)")
    }
}
