//
//  MusicFileRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI

struct MusicItemRow: View {
    var musicItem: MusicItem
    
    var body: some View {
        Text(musicItem.name)
    }
}

#Preview {
    let musicList = MusicData ().musicList
    return MusicItemRow (musicItem: musicList[0])
}
