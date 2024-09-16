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
    let playList: [PlayableItem]
}

#if targetEnvironment(simulator)
let attributeList: [Attribute] =  [
    Attribute (id: 0, name: "Embedded", playList: MusicData.resourcePlayableList),
]
#else
let attributeList: [Attribute] =  [
    Attribute (id: 0, name: "Songs", playList: MusicData.songPlayableList),
    Attribute (id: 1, name: "Embedded", playList: MusicData.resourcePlayableList),
    ]
#endif
