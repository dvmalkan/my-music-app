//
//  PlayNavigationView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/19/26.
//

import SwiftUI
import Playlist

struct PlayNavigationView: View {
    let appContext: AppContext
    
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic
    @State var firstTime: Bool = true

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        NavigationSplitView (columnVisibility: $columnVisibility) {
            PlaylistView (appContext: appContext, isCompact: horizontalSizeClass == .compact, firstTime: $firstTime)
                .navigationTitle ("Playlists")
        } detail: {
            PlayablesView (appContext: appContext)
        }
    }
}
