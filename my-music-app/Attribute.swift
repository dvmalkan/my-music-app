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
}

let attributeList: [Attribute] =  [
    Attribute (id: 0, name: "Albums"),
    Attribute (id: 1, name: "Artists"),
    Attribute (id: 2, name: "Genres"),
    Attribute (id: 3, name: "Songs")
    ]
