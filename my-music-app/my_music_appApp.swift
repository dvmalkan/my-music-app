//
//  my_music_appApp.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI
import AVKit
import Playlist
import MusicKit
import MediaPlayer
import MyUtilLib

@main
struct my_music_appApp: App {
#if os (iOS)
    @UIApplicationDelegateAdaptor var delegate: AppDelegate
#endif
    public private(set) static var initialized = false
    
    private static func checkAppleMusicSubscription (settings: PlaylistSettings) async -> Bool {
        do {
            let status = try await MusicSubscription.current
            switch status.canPlayCatalogContent {
            case true:
                settings.logInfo ("User has Apple Music subscription")
                return true
            default:
                settings.logInfo ("No subscription")
                return false
            }
        }
        catch {
            return false
        }
    }

    private static func loadAppleMusicPlaylists (playlistManager: PlaylistManager, settings: PlaylistSettings) {
        let query = MPMediaQuery.playlists ()
        let mediaPlaylists = query.collections as? [MPMediaPlaylist] ?? []
        for mediaPlaylist in mediaPlaylists {
            let name = mediaPlaylist.name ?? "Unnamed Apple Playlist"
            let mediaID = mediaPlaylist.persistentID
            let key = "\(mediaID)"
            
            do {
                // First check if the AppleMusicPlaylist is already loaded from the Db
                var playlist = playlistManager.getAppleMusicPlaylist (key: key)
                if playlist != nil {
                    try playlist!.setName (newName: name, propagateChange: false)
                } else {
                    playlist = try playlistManager.createAppleMusicPlaylist (key: key, name: name)
                }
                guard let playlist = playlist else { continue }
                
                settings.logInfo ("Apple Music Playlist: \(name)")
                let allPlaylist = playlistManager.allPlaylist
                for item in mediaPlaylist.items {
                    if let itemName = item.title {
                        if let playable = allPlaylist.getPlayableFor (playableName: itemName) {
                            settings.logInfo (" - found playable for - ItemName: \(itemName)")
                            playlist.addPlayable (playable: playable)
                            }
                        else {
                            settings.logInfo (" - no playable for - ItemName: \(itemName)")
                        }
                    }
                }
            }
            catch {
                settings.logError ("Error creating Apple Music playlist.. \(name): \(error)")
            }
        }
    }
    
    static func initialize () {
        if initialized { return }

        let settings = PlaylistSettings.sharedInit ()
        checkDeviceType (settings: settings)
        
        let dbURL = try! FileManager.default.url (for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            .appendingPathComponent("yoplay.sqlite")
        
        let playlistDb = PlaylistDb.initShared (dbURL: dbURL)
        
        let allPlaylist = getAllPlaylist (playlistDb: playlistDb, settings: settings)
        
        let playlistManager = PlaylistManager.sharedInit (allPlaylist: allPlaylist, settings: settings, playlistDb: playlistDb)
        let playablesManager = PlayablesManager.sharedInit (allPlaylist: allPlaylist, basePlaylist: allPlaylist, playlistManager: playlistManager, settings: settings, playlistDb: playlistDb)
        
        Task {
            let hasAppleMusicSubscription = await checkAppleMusicSubscription (settings: settings)
            settings.set (hasAppleMusicSubscription: hasAppleMusicSubscription)
            
            if settings.hasAppleMusicSubscription && settings.loadAppleMusic {
                loadAppleMusicPlaylists (playlistManager: playlistManager, settings: settings)
            }
        }
        
        let nowPlayableCommandHandler = NowPlayableCommandHandler.sharedInit (playablesManager: playablesManager)
        nowPlayableCommandHandler.setupMediaPlayerNoticationView ()
        
#if os (iOS)
        AudioInterruptHandler.sharedInit (playablesManager: playablesManager, settings: settings)
#endif
        
        initialized = true
    }
    
    init () {
        AppLog.info ("In App Init")
        my_music_appApp.initialize ()
    }
    
    // Setup the Primary Scene
    var body: some Scene {
        WindowGroup {
            let settings = PlaylistSettings.shared ()
            let playlistManager = PlaylistManager.shared ()
            let playablesManager = PlayablesManager.shared ()
            
            ContentView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings)
        }
    }
}
    
#if os (iOS)
/// AppDelegate: https://developer.apple.com/documentation/uikit/uiapplicationdelegate
/// Adapted from https://www.kodeco.com/books/swiftui-cookbook/v1.0/chapters/4-playing-audio-video-in-the-background-in-swiftui
class AppDelegate: UIResponder, UIApplicationDelegate {
    private var isAuthorizedForMusicKit = false
    
    // This method is called when the application finishes launching
    func application (_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        AppLog.info ("In AppDelegate")
        do {
            // Following setCategory is required only for AVAudioPlayer, doesn't seem to matter for AVPlayer.
            // TBD: For some reason .allowAirPlay fails .. need to look into later. Returns error code -50. See link below for explanation.
            // https://learn.microsoft.com/en-us/dotnet/api/avfoundation.avaudiosessionerrorcode?view=xamarin-ios-sdk-12
            // .mixWithOthers is not preferred, since the audio does not stop if another audio-based app starts or is going on.
            // OLD try audioSession.setCategory (.playback, mode: .default, options: [.mixWithOthers, .allowAirPlay])
            let audioSession = AVAudioSession.sharedInstance ()
            try audioSession.setCategory (.playback, mode: .default)
            
            Task {
                await requestMusicAuthorization ()
            }

            AppLog.info ("Playback OK")
        } catch {
            AppLog.error (error.localizedDescription)
        }

        return true
    }
    
    /*
     // Setup the CarPlay Scene - per manifest defined in Info.plist .. see element UIApplicationSceneManifest
     // Doesn't seem to be required, since the 'if' clause is never true (see below).
     // More details on whether this is required at: https://developer.apple.com/documentation/carplay/cptemplateapplicationscene
    func application (_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
            
        if connectingSceneSession.role == UISceneSession.Role.carTemplateApplication {  // This is never true .. needs to be looked into
            let scene =  UISceneConfiguration (name: "CarPlaySceneConfiguration", sessionRole: connectingSceneSession.role)
            scene.delegateClass = CarPlaySceneDelegate.self
            return scene
        } else {
            return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        }
    }
     */
    
    func application (_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    // This method is called whenever a user shares an audio file from another app to this app.
    func application (_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        // Call the method to copy the shared file to the app's Documents directory
        copyFileToDocuments(url: url)
        return true
    }

    
    private func copyFileToDocuments (url: URL) {
        let documentsDirectory = FileManager.default.urls (for: .documentDirectory, in: .userDomainMask).first!
        let destinationURL = documentsDirectory.appendingPathComponent (url.lastPathComponent)

        do {
            // Remove existing file if it exists
            try FileManager.default.removeItem (at: destinationURL)
        } catch {
            print ("No existing file found or error removing existing file.")
        }

        // Copy the file to the Documents directory
        do {
            try FileManager.default.copyItem (at: url, to: destinationURL)
            print ("Audio file successfully copied to \(destinationURL)")
        } catch {
            print ("Error copying file: \(error.localizedDescription)")
        }
    }
    
    private func requestMusicAuthorization () async {
        let status = await MusicAuthorization.request()

        switch status {
            case .authorized:
            isAuthorizedForMusicKit = true
            case .restricted:
            isAuthorizedForMusicKit = false
            case .notDetermined:
            isAuthorizedForMusicKit = false
            case .denied:
            isAuthorizedForMusicKit = false
            @unknown default:
            isAuthorizedForMusicKit = false
        }
    }
    
}
#endif

private func checkDeviceType (settings: PlaylistSettings) {
#if targetEnvironment(macCatalyst)
    settings.logInfo ("Running on MacBook (Catalyst)")
#elseif os(iOS)
    let deviceType = UIDevice.current.userInterfaceIdiom
    if deviceType == .phone {
        settings.logInfo ("Running on iPhone")
    } else if deviceType == .pad {
        settings.logInfo ("Running on iPad")
    }
#elseif os(macOS)
    settings.logInfo ("Running on macOS (MacBook or other macOS device)")
#else
    settings.logInfo ("Unknown platform")
#endif
}
