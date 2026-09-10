//
//  PlayNextGroupIntent.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/7/26.
//

import AppIntents
import Playlist

// PlayNextGroupIntent is simple parameterless intent that plays the first song of the next group of songs in the current playlist.
// It is used for Siri Shortcuts, and does not require any parameters.
// It works if the songs are organized in groups, e.g. by album, artist, or genre.
// It will play the first song of the next group in the current playlist.
@available(iOS 16.0, *)
struct PlayNextGroupIntent: AppIntent {
    static let title: LocalizedStringResource = "Play Next Group"
    static let description = IntentDescription ("Start playing the first song of the next group.")
    
    init () { }
    
    @MainActor
    func perform () async throws -> some IntentResult & ProvidesDialog {
        let appContext = my_music_appApp.getAppContext ()
        let actionContext = appContext.actionContext
        let actionManager = actionContext.actionManager
        
        do {
            let action = PlayNextGroupPlayableAction ()
            try actionManager.perform (action: action, actionContext: actionContext)
            return .result (dialog: IntentDialog ("Playing the next group"))
        } catch {
            return .result (dialog: IntentDialog ("The songs are not currently grouped."))
        }
    }
} // PlayIntent
