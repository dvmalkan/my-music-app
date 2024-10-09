//
//  AttributeRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI

struct PlaylistRow : View {
    var playlist: Playlist
    
    private func getImage () -> Image {
        guard let image = playlist.getImage () else { return Image ("music.note") }
        return image
    }
    
    var body: some View {
        HStack {
            getImage ()
                .resizable()
                .frame (width: 30, height: 30)
            Text (playlist.name)
                .foregroundColor (.primary)
                .font (.body)
        }
    }
}

#Preview {
    let playlistData = PlaylistProvider.get ()
    let playlists = playlistData.getPlaylists (filterText: "")
    PlaylistRow (playlist: playlists[0])
}
