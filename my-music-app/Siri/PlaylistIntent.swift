//
//  PlaylistIntents.swift
//  my-music-app
//
//  Created by Deepak Malkan on 8/7/26.
//

/* Not used anymore
import AppIntents
import Playlist
import UIKit

@available(iOS 16.0, *)
struct PlaylistEntity: AppEntity, Identifiable {

    nonisolated(unsafe) static var typeDisplayRepresentation = TypeDisplayRepresentation (name: "Playlist")
    nonisolated(unsafe) static var defaultQuery = PlaylistQuery ()

    let id: UUID
    let name: String
    let uiImage: UIImage?
    
    init (playlist: Playlist) {
        self.id = playlist.id
        self.name = playlist.name
        self.uiImage = playlist.getUIImage ()
    }

    var displayRepresentation: DisplayRepresentation {
        let pngImage = uiImage?.pngData ()
        if let pngImage {
            return DisplayRepresentation (title: "\(name)", image: .init (data: pngImage))
        } else {
            return DisplayRepresentation (title: "\(name)")
        }
    }
}

@available(iOS 16.0, *)
struct PlaylistQuery: EntityStringQuery {

    func entities (for identifiers: [PlaylistEntity.ID]) async throws -> [PlaylistEntity] {
        let appContext = await my_music_appApp.getAppContext ()
        let playlistManager = appContext.playlistManager
        let playlists = playlistManager.getPlaylists (filterText: "")

        return playlists
            .filter { identifiers.contains ($0.id) }
            .map { PlaylistEntity (playlist: $0) }
    }

    func entities (matching string: String) async throws -> [PlaylistEntity] {
        let appContext = await my_music_appApp.getAppContext ()
        let playlistManager = appContext.playlistManager
        let playlists = playlistManager.getPlaylists (filterText: string)

        return playlists.map { PlaylistEntity(playlist: $0) }
    }
    
    /*
    func suggestedEntities () async throws -> [PlaylistEntity] {
        let appContext = await my_music_appApp.getAppContext ()
        let playlistManager = appContext.playlistManager
        let playlists = playlistManager.getPlaylists (filterText: "")

        return playlists.map { PlaylistEntity (playlist: $0) }
    }
     */
}

@available(iOS 16, *)
struct PlaylistIntent: AppIntent {
    static let title: LocalizedStringResource = "Select"
    static let description = IntentDescription ("Select a Playlist.")
    static let openAppWhenRun = true
    // static let supportedModes: IntentModes = [.foreground(.immediate)]

    @Parameter(title: "Playlist")
    var playlist: PlaylistEntity

    @MainActor
    func perform () async throws -> some IntentResult {
        let appContext = my_music_appApp.getAppContext ()
        let actionContext = appContext.actionContext
        let actionManager = actionContext.actionManager
        
        let action = PlayPlaylistAction (playlistID: playlist.id)
        try actionManager.perform (action: action, actionContext: actionContext)
        
        return .result ()
    }
}
*/
