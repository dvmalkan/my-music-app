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
            Label ("Toggle in Playlist", systemImage: inPlaylist ? "checkmark" : "plus.circle")
                .labelStyle (.iconOnly)
                .foregroundStyle (.red)
        }
    }
}

#Preview {
    InPlaylistButton (inPlaylist: .constant (true))
}
