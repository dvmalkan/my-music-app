//
//  Attribute.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import Foundation

struct Attribute: Identifiable {
    let id: Int
    let name: String
    let playList: [Playable]
}

#if targetEnvironment(simulator)
let attributeList: [Attribute] =  [
    Attribute (id: 0, name: "Embedded", playList: MusicData.resourcePlayableList),
]
#else
let attributeList: [Attribute] =  [
    Attribute (id: 0, name: "User Library", playList: MusicData.songPlayableList),
    Attribute (id: 1, name: "Embedded", playList: MusicData.resourcePlayableList),
    ]
#endif
