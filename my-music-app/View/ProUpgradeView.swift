//
//  ProUpgradeView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/27/26.
//

import SwiftUI

struct ProUpgradeView: View {

    let appContext: AppContext
    let title: String
    let canBeDismissed: Bool

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack (spacing: 20) {

                Text (title)
                    .font (.title)

                Text ("\(appContext.applicationName) Pro opens up the following functionality")
                    .font (.headline)
                    .fontWeight (.semibold)

                VStack (alignment: .leading, spacing: 10) {
                    Label ("Create playlists", systemImage: "music.note.list")
                    Label ("Create playlists from filter expressions",
                          systemImage: "line.3.horizontal.decrease")
                    Label ("Build / Manage your Local Library of songs", systemImage: "folder")
                    Label ("Edit local song tags and properties", systemImage: "pencil")
                }

                Spacer ()

                Button ("Subscribe to Pro") {
                    // StoreKit purchase will go here.
                }
                .buttonStyle (.borderedProminent)

                if canBeDismissed {
                    Button ("😢  Not Now") {
                        dismiss ()
                    }
                }
            }
            .padding ()
            .navigationTitle ("\(appContext.applicationName) Pro")
            .navigationBarTitleDisplayMode (.inline)
        }
    }
}
