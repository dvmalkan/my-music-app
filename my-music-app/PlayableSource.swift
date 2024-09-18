//
//  Attribute.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import Foundation

/// PlayableSource maintains a list of Playables from a given source.
/// Currently we can have two sources:
///     (1) The list of music items embedded with the app &
///     (2) The list of music items stored in the user library on the iPhone/iPad
struct PlayableSource: Identifiable {
    let id: Int
    let name: String
    let playables: [Playable]?
    
    static var playableSourceList: [PlayableSource]?

    static func setupPlayableSourceList () {
#if targetEnvironment(simulator)
        playableSourceList =  [
            PlayableSource (id: 0, name: "Embedded", playables: MusicData.resourcePlayableList),
        ]
#else
        playableSourceList =  [
            PlayableSource (id: 0, name: "User Library", playables: MusicData.songPlayableList),
            PlayableSource (id: 1, name: "Embedded", playables: MusicData.resourcePlayableList),
        ]
#endif
    }
    
}
