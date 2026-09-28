//
//  EditorNavigationView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/14/26.
//

import SwiftUI
import Playlist

struct EditorNavigationView: View {
    let appContext: AppContext

    @StateObject private var editorPlayablesSelection = EditorPlayablesSelection ()
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        if appContext.subscriptionManager.hasFullAccess {
            if horizontalSizeClass == .compact {
                NavigationStack {
                    FolderPlayablesView (appContext: appContext, editorPlayablesSelection: editorPlayablesSelection)
                        .navigationTitle (LOCAL_PLAYLIST_NAME)
                }
            } else {
                NavigationSplitView {
                    FolderPlayablesView (appContext: appContext, editorPlayablesSelection: editorPlayablesSelection)
                        .navigationTitle (LOCAL_PLAYLIST_NAME)
                } detail: {
                    TagEditorView (appContext: appContext, playables: editorPlayablesSelection.playables, mode: .ViewOnly)
                }
            }
        } else {
            ProUpgradeView (appContext: appContext, title: "To build / manage local library of songs", canBeDismissed: false)
        }
    }
}

// Mark: - EditorPlayablesSelection

final class EditorPlayablesSelection: ObservableObject {

    /// The Playables currently selected in the Local Folder.
    ///
    /// - One item when a single song is selected.
    /// - Multiple items when Select mode is being used.
    /// - Empty when nothing is selected.
    @Published var playables: [Playable] = []

    /// True while the Local Folder list is in multi-select mode.
    @Published var inSelectMode = false

    func setSelection (playables: [Playable]) {
        self.playables = playables
    }

    func clearSelection () {
        playables.removeAll ()
    }
}

