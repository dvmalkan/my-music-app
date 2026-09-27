//
//  ProUpgradeView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/27/26.
//

import SwiftUI

struct ProUpgradeView: View {

    let appContext: AppContext

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack (spacing: 20) {

                Text ("\(appContext.applicationName) Pro")
                    .font (.title)
                    .fontWeight (.semibold)

                Text ("Make your music library your own.")
                    .font (.headline)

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

                Button ("😢  Not Now") {
                    dismiss ()
                }
            }
            .padding ()
            .navigationTitle ("\(appContext.applicationName) Pro")
            .navigationBarTitleDisplayMode (.inline)
        }
    }
}
