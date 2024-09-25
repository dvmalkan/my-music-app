//
//  MusicFileRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI

struct PlayableRow: View {
    var playable: Playable
    var organizeBy: String

    var body: some View {
        HStack (spacing: 3) {
            playable.playableItem.getImage ()
                .resizable ()
                .frame (width: 40, height: 40)
                .aspectRatio(contentMode: .fit)
            VStack (alignment: .leading, spacing: 3) {
                Text (playable.name)
                    .foregroundColor (.primary)
                    .font (.headline)
                Text (playable.playableItem.getProperty (property: getOrganizeByProperty (organizeBy: organizeBy)) ?? "")
                    .foregroundColor (.secondary)
                    .font (.subheadline)
            }
        }
    }
}

#Preview {
    let playableSource = PlayableSource.playableSources![0]
    let playList = playableSource.playables
    PlayableRow (playable: playList![0], organizeBy: "Song")
}
