//
//  TagEditorSheetView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/14/26.
//

import SwiftUI
import Playlist

struct TagEditorSheetView: View {
    let appContext: AppContext
    let playables: [Playable]
    
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            TagEditorView (appContext: appContext, playables: playables)
                .toolbar {
                    ToolbarItem (placement: .topBarLeading) {
                        Button {
                            dismiss ()
                        }
                        label: {
                            Image (systemName: "chevron.left")
                            Text (LOCAL_PLAYLIST_NAME)
                        }
                    }
                }
        }
    }
} // TagEditorSheetView
