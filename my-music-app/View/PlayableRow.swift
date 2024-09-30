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

    func getFirstLine () -> String {
        return playable.name
    }
    
    func getSecondLine () -> String {
        return (playable.playableItem.getProperty (
            property: getOrganizeByProperty (organizeBy: organizeBy)) ?? "")
    }
    
    var body: some View {
        HStack (spacing: 3) {
            playable.playableItem.getImage ()
                .resizable ()
                .frame (width: 40, height: 40)
                .aspectRatio(contentMode: .fit)
            VStack (alignment: .leading, spacing: 3) {
                Text (getFirstLine ())
                    .foregroundColor (.primary)
                    .font (.body)
                Text (getSecondLine ())
                    .foregroundColor (.secondary)
                    // .font(.callout)
                    .font (Font.custom ("OpenSans-Bold", size: 12.3))
            }
        }
    }
}

#Preview {
    let playableSource = PlayableSource.playableSources![0]
    let playList = playableSource.playables
    PlayableRow (playable: playList![1], organizeBy: "Song")
}
