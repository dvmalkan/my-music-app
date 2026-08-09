//
//  PlaylistIntents.swift
//  my-music-app
//
//  Created by Deepak Malkan on 8/7/26.
//

import AppIntents
import Playlist

@available(iOS 16.0, *)
struct PlaylistEntity: AppEntity, Identifiable {

    nonisolated(unsafe) static var typeDisplayRepresentation = TypeDisplayRepresentation (name: "Playlist")
    nonisolated(unsafe) static var defaultQuery = PlaylistQuery ()

    let id: UUID
    let name: String
    
    init (playlist: Playlist) {
            self.id = playlist.id
            self.name = playlist.name
        }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
}

@available(iOS 16.0, *)
struct PlaylistQuery: EntityStringQuery {

    func entities (for identifiers: [PlaylistEntity.ID]) async throws -> [PlaylistEntity] {
        let appContext = await my_music_appApp.getAppContext ()
        let playlistManager = appContext.playlistManager
        let playlists = playlistManager.getPlaylists(filterText: "")

        return playlists
            .filter { identifiers.contains($0.id) }
            .map { PlaylistEntity (playlist: $0) }
    }

    func entities (matching string: String) async throws -> [PlaylistEntity] {
        let appContext = await my_music_appApp.getAppContext ()
        let playlistManager = appContext.playlistManager
        let playlists = playlistManager.getPlaylists (filterText: string)

        return playlists.map { PlaylistEntity(playlist: $0) }
    }
    
    func suggestedEntities () async throws -> [PlaylistEntity] {
        let appContext = await my_music_appApp.getAppContext ()
        let playlistManager = appContext.playlistManager
        let playlists = playlistManager.getPlaylists (filterText: "")

        return playlists.map { PlaylistEntity (playlist: $0) }
    }
}

@available(iOS 16, *)
struct PlayPlaylistIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Playlist"

    static let description = IntentDescription ("Play/Start/Begin a YoPlay Playlist.")

    static let openAppWhenRun = true

    @Parameter(title: "Playlist")
    var playlist: PlaylistEntity

    func perform () async throws -> some IntentResult {
        let appContext = await my_music_appApp.getAppContext ()
        
        try await MainActor.run {
            let actionContext = appContext.actionContext
            let actionManager = actionContext.actionManager
            
            let action = PlayPlaylistAction (playlistID: playlist.id)
            try actionManager.perform (action: action, actionContext: actionContext)
        }

        return .result ()
    }
}

@available(iOS 16.0, *)
struct YoPlayShortcuts: AppShortcutsProvider {

    static var appShortcuts: [AppShortcut] {
        AppShortcut (
            intent: PlayPlaylistIntent(),
            phrases: [
                "Play \(\.$playlist) in \(.applicationName)",
                "Start \(\.$playlist) in \(.applicationName)",
                "Begin \(\.$playlist) in \(.applicationName)"
            ],
            shortTitle: "Play Playlist",
            systemImageName: "music.note.list"
        )
    }
}
