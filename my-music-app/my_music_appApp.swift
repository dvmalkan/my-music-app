//
//  my_music_appApp.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI
import AVKit
import Playlist

@main
struct my_music_appApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            let allPlaylist = getAllPlaylist ()
            
            let dbURL = try! FileManager.default.url (for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
                        .appendingPathComponent("yoplay.sqlite")
            
            let playlistDb = PlaylistDb (dbURL: dbURL)

            let settings = PlaylistSettings ()
            let playlistManager = PlaylistManager (allPlaylist: allPlaylist, playlistDb: playlistDb, loadMetadataTask: loadMetadataAsTask)
            let playablesManager = PlayablesManager (allPlaylist: allPlaylist, basePlaylist: allPlaylist, settings: settings)

            ContentView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings)
        }
    }
    
    /// AppDelegate
    /// Adapted from https://www.kodeco.com/books/swiftui-cookbook/v1.0/chapters/4-playing-audio-video-in-the-background-in-swiftui
    class AppDelegate: NSObject, UIApplicationDelegate {
        
        // This method is called when the application finishes launching
        func application (_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
            debugPrint ("In AppDelegate")
            let audioSession = AVAudioSession.sharedInstance ()
            do {
                // TBD: For some reason .allowAirPLay fails .. need to look into later. Give error code -50. See link below for explanation.
                // https://learn.microsoft.com/en-us/dotnet/api/avfoundation.avaudiosessionerrorcode?view=xamarin-ios-sdk-12
                // .mixWithOthers is not preferred, since the audio does not stop if another audio-based app starts or is going on.
                // try audioSession.setCategory (.playback, mode: .default, options: [.mixWithOthers, .allowAirPlay])
                try audioSession.setCategory (.playback, mode: .default)
                try audioSession.setActive (true)

                debugPrint ("Playback OK")
            } catch {
                debugPrint (error)
            }

            return true
        }
    }
}
