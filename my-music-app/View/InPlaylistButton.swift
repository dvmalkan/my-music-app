//
//  InPlaylistButton.swift
//  my-music-app
//
//  Created by Deepak Malkan on 10/6/24.
//

import SwiftUI

struct InPlaylistButton: View {
    @Binding var inPlaylist: Bool
    
    var body: some View {
        Button {
            inPlaylist.toggle ()
        } label: {
            Label ("Toggle in Playlist", systemImage: inPlaylist ? "star.fill" : "star")
                .labelStyle (.iconOnly)
                .foregroundStyle (.yellow)
        }
    }
}

#Preview {
    InPlaylistButton (inPlaylist: .constant (true))
}
