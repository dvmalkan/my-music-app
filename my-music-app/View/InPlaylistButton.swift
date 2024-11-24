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
            if inPlaylist {
                Label ("Toggle in Playlist", systemImage: "checkmark")
                    .labelStyle (.iconOnly)
                    .foregroundStyle (.red)
            } else {
                Label ("Toggle in Playlist", systemImage: "plus.circle")
                    .labelStyle (.iconOnly)
                    .foregroundStyle (.red)
            }
        }
    }
}

#Preview {
    InPlaylistButton (inPlaylist: .constant (true))
}
