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
    let attribute = attributeList[0]
    let playList = attribute.playList
    return PlayableRow (playable: playList[0])
}
