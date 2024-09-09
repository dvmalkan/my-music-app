//
//  MusicFileRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI

struct MusicFileRow: View {
    var musicFile: MusicFile
    
    var body: some View {
        Text(musicFile.name)
    }
}

#Preview {
    let musicList = MusicData ().musicList
    return MusicFileRow (musicFile: musicList[0])
}
