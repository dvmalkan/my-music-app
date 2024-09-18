//
//  MusicFileRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI

struct PlayableRow: View {
    var playable: Playable
    
    var body: some View {
        Text (playable.name)
    }
}

#Preview {
    let playableSource = PlayableSource.playableSourceList![0]
    let playList = playableSource.playables
    return PlayableRow (playable: playList![0])
}
