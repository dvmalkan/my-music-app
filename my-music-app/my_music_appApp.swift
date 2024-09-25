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
            ContentView()
        }
    }
    
    /// AppDelegate
    /// Adapted from https://www.kodeco.com/books/swiftui-cookbook/v1.0/chapters/4-playing-audio-video-in-the-background-in-swiftui
    class AppDelegate: NSObject, UIApplicationDelegate {
        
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

            MusicData.setup ()
            PlayableSource.setupPlayableSourceList ()
                
            Task {
                for playableSource in PlayableSource.playableSources! {
                    await Playable.loadMetadata (playables: playableSource.playables!)
                }
            }
            return true
        }
    }
}
