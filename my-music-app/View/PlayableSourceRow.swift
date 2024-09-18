//
//  AttributeRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI

struct PlayableSourceRow : View {
    var playableSource: PlayableSource
    
    var body: some View {
        Text (playableSource.name)
    }
}

#Preview {
    PlayableSourceRow (playableSource: PlayableSource.playableSourceList![0])
}
