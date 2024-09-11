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
    let playableList = MusicData.get ().playableList
    let playableItem = playableList[0]
    return MusicItemRow (playableItem: playableItem)
}
