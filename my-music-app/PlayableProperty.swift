//
//  PlayableProperty.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/25/24.
//

/// List of commonly used id3_2 tags/properties
enum PlayableProperty: String {
    case Album = "album"
    case Artist = "artist"
    case Composer = "composer"
    case Genre = "genre"
    case Language = "language"
    case Title = "title"
    case Track = "track"
    case Year = "year"
}

struct PlayablePropertyData {
    let property: PlayableProperty
    let tagId: String
    
    init (property: PlayableProperty, tagId: String) {
        self.property = property
        self.tagId = tagId
    }
}

let PlayablePropertyDict: [PlayableProperty: PlayablePropertyData] = [
    PlayableProperty.Album: PlayablePropertyData (property: .Album, tagId: "id3/TALB"),
    PlayableProperty.Artist: PlayablePropertyData (property: .Artist, tagId: "id3/TPE1"),
    PlayableProperty.Composer: PlayablePropertyData (property: .Composer, tagId: "id3/TCOM"),
    PlayableProperty.Genre: PlayablePropertyData (property: .Genre, tagId: "id3/TCON"),
    PlayableProperty.Language: PlayablePropertyData (property: .Language, tagId: "id3/TLAN"),
    PlayableProperty.Title: PlayablePropertyData (property: .Title, tagId: "id3/TIT2"),
    PlayableProperty.Track: PlayablePropertyData (property: .Track, tagId: "id3/TRCK"),
    PlayableProperty.Year: PlayablePropertyData (property: .Year, tagId: "id3/TYER"),
    ]

// A Dictionary keyed on tagId
func getTagIdPlayablePropertyDict () -> [String: PlayablePropertyData] {
    var tagIdDict = [String: PlayablePropertyData] ()
    
    for (_, playablePropertyData) in PlayablePropertyDict {
        tagIdDict[playablePropertyData.tagId] = playablePropertyData
    }
    
    return tagIdDict
}
