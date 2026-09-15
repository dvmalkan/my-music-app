//
//  TagEditorView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/14/26.
//

import SwiftUI
import Playlist

struct TagEditorView: View {
    let appContext: AppContext
    let playables: [Playable]

    var body: some View {
        Group {
            if playables.isEmpty {
                ContentUnavailableView(
                    "No Song Selected",
                    systemImage: "music.note",
                    description: Text("Select a song to view its tags.")
                )
            } else {
                List {
                    Section("Selection") {
                        Text("\(playables.count) song\(playables.count == 1 ? "" : "s") selected")
                    }

                    Section("Tags") {
                        Text("Tag editor coming next...")
                    }
                }
            }
        }
        .navigationTitle(
            playables.count == 1
                ? "Song"
                : playables.isEmpty
                    ? "Tag Editor"
                    : "Songs"
        )
    }
}
