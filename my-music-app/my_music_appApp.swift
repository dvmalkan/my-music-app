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
        func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
            print ("In AppDelegate")
            do {
                // try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers, .allowAirPlay])
                try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.allowAirPlay])
                print("Playback OK")
            } catch {
                print (error)
            }

            do {
                try AVAudioSession.sharedInstance ().setActive (true)
                print("Session is Active")
            } catch {
                print (error)
            }
                
            MusicData.setup ()
            PlayableSource.setupPlayableSourceList ()
                
            Task {
                for playableSource in PlayableSource.playableSourceList! {
                    await Metadata.load (playables: playableSource.playables!)
                }
            }
            return true
        }
    }
}
