//
//  PlayIntent.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/26.
//
import AppIntents
import Playlist

// PlayIntent is simple intent that just opens the app and starts playing the current playlist.
// It is used for Siri Shortcuts, and does not require any parameters.
@available(iOS 16.0, *)
struct PlayIntent: AppIntent {
    static let title: LocalizedStringResource = "Play"
    static let description = IntentDescription ("Start playing the current playlist.")
    static let openAppWhenRun = true
    //static let supportedModes: IntentModes = [.foreground(.immediate)]
    
    init () { }
    
    @MainActor
    func perform () async throws -> some IntentResult {
        let appContext = my_music_appApp.getAppContext ()
        let actionContext = appContext.actionContext
        let actionManager = actionContext.actionManager
        
        let action = PlayPlayableAction (fromStart: true, userInitiated: true)
        try actionManager.perform (action: action, actionContext: actionContext)
        return .result ()
    }
} // PlayIntent
