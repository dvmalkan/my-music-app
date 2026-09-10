//
//  SelectPlaylistIntent.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/9/26.
//

import AppIntents
import Playlist

struct SelectPlaylistIntent: AppIntent {
    static let title: LocalizedStringResource = "Select Playlist"
    static let description = IntentDescription ("Select and Play Playlist in the App.")
    static let openAppWhenRun = true
    // static let supportedModes: IntentModes = [.foreground(.immediate)]
    
    @Parameter(title: "Select Playlist?")
    var query: String
    
    @MainActor
    func perform () async throws -> some IntentResult {
        let appContext = my_music_appApp.getAppContext ()
        let actionContext = appContext.actionContext
        let actionManager = actionContext.actionManager
        
        // Try to find an existing playlist whose name matches the target.
        let playlist = findPlaylist (filterExpression: query, appContext: appContext)
        if let playlist {
            let action = PlayPlaylistAction (playlistID: playlist.id)
            
            try actionManager.perform (action: action, actionContext: actionContext)
            return .result ()
        }
        return .result ()
    }
    
    private func findPlaylist (filterExpression: String, appContext: AppContext) -> Playlist? {
        let playlistManager = appContext.playlistManager
        let playlists = playlistManager.getPlaylists (filterExpression: filterExpression)
        
        // Return the first matching playlist, if any.
        return playlists.count > 0 ? playlists.first : nil
    }
}
