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
    private static var initialized = false
    private static var appContext: AppContext? = nil
    private static var audioInterruptHandler: AudioInterruptHandler? = nil
    private static var nowPlayableCommandHandler: NowPlayableCommandHandler?

    // private static var initializationTask: Task<Void, Never>?
    
    // checkAppleMusicSubscription needs an internet connection to determine if user has a subscription
    private static func checkAppleMusicSubscription (settings: PlaylistSettings) async -> Bool {
        do {
            let status = try await MusicSubscription.current
            switch status.canPlayCatalogContent {
            case true:
                AppLog.info ("User has Apple Music subscription")
                return true
            default:
                AppLog.info ("User does not have Apple Music subscription")
                return false
            }
        }
        catch {
            AppLog.info ("Cannot determine if User has Apple Music Subscription, assuming no subscription")
            return false
        }
    }
    
    private static func dumpPlaylist(_ playlist: MPMediaPlaylist) {
        print("────────────────────────")
        print("Name:       \(playlist.name ?? "")")
        print("ID:         \(playlist.persistentID)")
        print("Count:      \(playlist.count)")
        print("Attributes: \(playlist.playlistAttributes.rawValue)")
        print("MediaTypes: \(playlist.mediaTypes.rawValue)")
        print("Description:\(playlist.description)")
    }

    // To load the apple-music playlists, assume that all playables have already been loaded
    private static func loadAppleMusicPlaylists (playlistManager: PlaylistManager, settings: PlaylistSettings) {
        let query = MPMediaQuery.playlists ()
        let mediaPlaylists = query.collections as? [MPMediaPlaylist] ?? []
        for mediaPlaylist in mediaPlaylists {
            
            // dumpPlaylist (mediaPlaylist)
            
            // Do not bother with a mediaPlaylist if it's count is zero.
            if mediaPlaylist.count <= 0 { continue }
            
            let playlistName = mediaPlaylist.name ?? "Unnamed Apple Playlist"
            let mediaID = mediaPlaylist.persistentID
            let key = "\(mediaID)"
            
            do {
                // First check if the AppleMusicPlaylist is already loaded from the Db
                var playlist = playlistManager.getAppleMusicPlaylist (key: key)
                if let playlist {
                    try playlist.setName (newName: playlistName, propagateChange: false)
                } else {
                    playlist = try playlistManager.createAppleMusicPlaylist (key: key, name: playlistName)
                }
                guard let playlist = playlist else { continue }
                
                // Next seed up its Playables
                let allPlaylist = playlistManager.allPlaylist
                for mediaItem in mediaPlaylist.items {
                    let playableKey = PlayableKey (mediaItem: mediaItem)
                    if let playable = allPlaylist.getPlayableFor (playableKey: playableKey) {
                        // AppLog.info ("Apple Playlist: \(playlistName) - found playable for - \(itemName)")
                        playlist.addPlayable (playable: playable)
                    }
                    else {
                        // AppLog.info ("Apple Playlist: \(playlistName) - no playable for - \(itemName)")
                    }
                }
            } catch {
                AppLog.error ("Error creating Apple Music playlist.. \(playlistName): \(error)")
            }
        }
    }
    
    private static func createAppFolders () {
        
        let fileManager = FileManager.default
        let appFilesAndFolders = AppFilesAndFolders.shared
        try? fileManager.createDirectory (at: appFilesAndFolders.audioFolderURL, withIntermediateDirectories: true)
        try? fileManager.createDirectory (at: appFilesAndFolders.databaseFolderURL, withIntermediateDirectories: true)
    }
    
    static func getAppContext () -> AppContext {
        if appContext == nil {
            my_music_appApp.initialize ()
        }
        
        guard let appContext else {
            fatalError ("Cannot get Application Context")
        }
        
        return appContext
    }
    
    static func initialize () {
        if initialized { return }
        
        let subscriptionManager = SubscriptionManager ()
        
        let logURL = AppFilesAndFolders.shared.logFileURL
        let persistentLog = PersistentLog (fileURL: logURL)
        AppLog.shared.set (persistentLog: persistentLog)
        
        AppLog.info ("Initializing my_music_appApp")
        
        NSSetUncaughtExceptionHandler { exception in
            AppLog.error ("========== UNCAUGHT EXCEPTION ==========")
            AppLog.error ("Name: \(exception.name)")
            AppLog.error ("Reason: \(exception.reason ?? "nil")")
            AppLog.error ("UserInfo: \(exception.userInfo ?? [:])")
            AppLog.error ("Call stack:")
            AppLog.error (exception.callStackSymbols.joined(separator: "\n"))
            AppLog.error ("=========================================")
        }
        
        let settings = PlaylistSettings ()
        checkDeviceType (settings: settings)
        
        // Allow autoGeneratedPlaylists only on full-access
        if !subscriptionManager.hasFullAccess {
            settings.createAutoGeneratedPlaylists = false
        }

        createAppFolders ()
        
        // Use migrate function only when the location of sqlite DB moves.
        // If it needs to be used after a public (or beta) release, then associate with app version to setup paths appropriately.
        // migrateDatabaseLocationIfNeeded ()
        
        let dbURL = AppFilesAndFolders.shared.sqliteDBURL
        AppLog.info ("dbURL = \(dbURL)")
        
        let playlistDb = PlaylistDb (dbURL: dbURL)
        
        do {
            let regularAudioEngineManager = AVAudioEngineManager ()
            let previewAudioEngineManager = AVAudioEngineManager ()
            
            try playlistDb.openOrCreate ()
            
            let allPlaylist = try getAllPlaylist (playlistDb: playlistDb, settings: settings)
            
            try playlistDb.completeUpgradeToVersion5 (allPlaylist: allPlaylist)
            
            let playContext = PlayContext (audioEngineManager: regularAudioEngineManager)
            let playlistManager = PlaylistManager (allPlaylist: allPlaylist, settings: settings, playlistDb: playlistDb)
            let playablesManager = PlayablesManager (playContext: playContext, allPlaylist: allPlaylist, basePlaylist: allPlaylist, playlistManager: playlistManager, settings: settings, playlistDb: playlistDb)
            
            /*initializationTask = Task { */
            Task {
                let hasAppleMusicSubscription = await checkAppleMusicSubscription (settings: settings)
                settings.hasAppleMusicSubscription = hasAppleMusicSubscription
                
                if hasAppleMusicSubscription && settings.loadAppleMusic {
                    loadAppleMusicPlaylists (playlistManager: playlistManager, settings: settings)
                    
                    do {
                        try playlistManager.clearDeletedAppleMusicPlaylists ()
                    }
                    catch {
                        AppLog.error ("Failed to clear deleted Apple Music playlists: \(error)")
                        // okay to continue and not raise fatal error.
                    }
                }
            }
            
            let actionManager = ActionManager ()

            self.appContext = AppContext (
                subscriptionManager: subscriptionManager,
                actionManager: actionManager,
                playlistManager: playlistManager,
                playablesManager: playablesManager,
                playlistSettings: settings,
                regularAudioEngineManager: regularAudioEngineManager,
                previewAudioEngineManager: previewAudioEngineManager,
                playlistDb: playlistDb)
            
            self.nowPlayableCommandHandler = NowPlayableCommandHandler (appContext: appContext!)
            
#if os (iOS)
            self.audioInterruptHandler = AudioInterruptHandler (appContext: appContext!)
#endif
            if #available(iOS 16.0, *) {
                AppShortcuts.updateAppShortcutParameters ()
            } else {
                // Fallback on earlier versions
            }
            
            initialized = true
        } catch {
            let message = "Failed to initialize correctly. Error: \(error)"
            AppLog.error (message)
            fatalError (message)
        }
    }
    
    init () {
        AppLog.info ("In App Init")
        my_music_appApp.initialize ()
    }
    
    // Setup the Primary Scene
    var body: some Scene {
        WindowGroup {
            ContentView (appContext: my_music_appApp.appContext!)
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
        
        do {
            // Following setCategory is required only for AVAudioPlayer, doesn't seem to matter for AVPlayer.
            // TBD: For some reason .allowAirPlay fails .. need to look into later. Returns error code -50.
            // See link below for explanation.
            // https://learn.microsoft.com/en-us/dotnet/api/avfoundation.avaudiosessionerrorcode?view=xamarin-ios-sdk-12
            // .mixWithOthers is not preferred.
            // OLD try audioSession.setCategory (.playback, mode: .default, options: [.mixWithOthers, .allowAirPlay])
            let audioSession = AVAudioSession.sharedInstance ()
            try audioSession.setCategory (.playback, mode: .default)
            // try audioSession.setActive (true)
        } catch {
            AppLog.error (error.localizedDescription)
        }
        Task {
            await requestMusicKitAuthorization ()
        }
        AppLog.info ("Playback OK")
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
    
    
    func application (_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration (name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    /*
    // This method is called whenever a user shares an audio file from another app to this app.
    func application (_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        // Call the method to copy the shared file to the app's Documents directory
        
        importAudioFile (url: url)
        return true
    }
     */
    
    
    private func requestMusicKitAuthorization () async {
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
} // AppDelegate
#endif

private func checkDeviceType (settings: PlaylistSettings) {
#if targetEnvironment(macCatalyst)
    settings.logInfo ("Running on MacBook (Catalyst)")
#elseif os(iOS)
    let deviceType = UIDevice.current.userInterfaceIdiom
    if deviceType == .phone {
        AppLog.info ("Running on iPhone")
    } else if deviceType == .pad {
        AppLog.info ("Running on iPad")
    }
#elseif os(macOS)
    AppLog.info ("Running on macOS (MacBook or other macOS device)")
#else
    AppLog.info ("Unknown platform")
#endif
}
