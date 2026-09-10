//
//  AppShortcuts.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/26.
//

import AppIntents
import Playlist

@available(iOS 16.0, *)
struct AppShortcuts: AppShortcutsProvider {

    static var appShortcuts: [AppShortcut] {
        
        AppShortcut (
            intent: PlayIntent (),
            phrases: [
                "Play \(.applicationName)",
                "Play in \(.applicationName)",
            ],
            shortTitle: "Play",
            systemImageName: "play.fill"
        )
        
        AppShortcut (
            intent: GroupByIntent (),
            phrases: [
                "Group By \(\.$groupBy) in \(.applicationName)",
            ],
            shortTitle: "Group By",
            systemImageName: "rectangle.3.group.fill"
        )
        
        AppShortcut (
            intent: PlayNextGroupIntent (),
            phrases: [
                "Next Group in \(.applicationName)",
                "Play Next Group in \(.applicationName)",
            ],
            shortTitle: "Play Next Group",
            systemImageName: "arrowshape.turn.up.forward"
        )

        AppShortcut (
            intent: PlayPreviousGroupIntent (),
            phrases: [
                "Previous Group in \(.applicationName)",
                "Play Previous Group in \(.applicationName)",
            ],
            shortTitle: "Play Previous Group",
            systemImageName: "arrowshape.turn.up.backward"
        )

        AppShortcut (
            intent: SelectPlaylistIntent (),
            phrases: [
                "Select Playlist in \(.applicationName)",
            ],
            shortTitle: "Select Playlist",
            systemImageName: "magnifyingglass"
        )
        AppShortcut (
            intent: FindMusicIntent (),
            phrases: [
                "Find Music in \(.applicationName)",
            ],
            shortTitle: "Find Music",
            systemImageName: "magnifyingglass"
        )
    }
}
