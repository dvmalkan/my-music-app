//
//  FindMusicIntent.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/26.
//
import AppIntents
import Playlist

struct FindMusicIntent: AppIntent {
    static let title: LocalizedStringResource = "Find Music"
    static let description = IntentDescription ("Find and Play music in the App.")
    static let openAppWhenRun = true
    // static let supportedModes: IntentModes = [.foreground(.immediate)]
    
    @Parameter(title: "Find Music?")
    var query: String
    
    @MainActor
    func perform () async throws -> some IntentResult {
        let appContext = my_music_appApp.getAppContext ()
        let actionContext = appContext.actionContext
        let actionManager = actionContext.actionManager

        // Treat the "query" as a filter expression. Apply it on the current Playlist
        let action = ApplyFilterExpressionPlayableAction (filterExpression: query)
        try actionManager.perform (action: action, actionContext: actionContext)
        return .result ()
    }
}
