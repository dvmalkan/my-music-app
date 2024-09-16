//
//  MusicFileRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI

struct MusicItemRow: View {
    var playableItem: PlayableItem
    
    var body: some View {
        Text (playableItem.name)
    }
}

#Preview {
    let attribute = attributeList[0]
    let playList = attribute.playList
    return MusicItemRow (playableItem: playList[0])
}
