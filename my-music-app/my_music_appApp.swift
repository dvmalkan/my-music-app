//
//  my_music_appApp.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI
import AVKit

@main
struct my_music_appApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView (playlistProvider: PlaylistProvider.get ())
        }
    }
    
    /// AppDelegate
    /// Adapted from https://www.kodeco.com/books/swiftui-cookbook/v1.0/chapters/4-playing-audio-video-in-the-background-in-swiftui
    class AppDelegate: NSObject, UIApplicationDelegate {
        
        func loadMetadata (playlist: StaticPlaylist?) async {
            guard let playlist = playlist else { return }
            guard let playables = playlist.getPlayables () else { return }
            for playable in playables {
                await playable.playableItem.loadMetadata ()
            }
        }
        
        // This method is called when the application finishes launching
        func application (_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
            print ("In AppDelegate")
            let audioSession = AVAudioSession.sharedInstance()
            do {
                // try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers, .allowAirPlay])
                try audioSession.setCategory (.playback, mode: .default, options: [.allowAirPlay])
                try audioSession.setActive (true)
                
                print("Playback OK")
            } catch {
                print (error)
            }

            PlaylistProvider.setupAllPlaylist ()
                
            Task {
                let allPlaylist = PlaylistProvider.allPlaylist
                await loadMetadata (playlist: allPlaylist)
            }
            return true
        }
    }
}
