//
//  FolderPlayableRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 6/23/26.
//
import SwiftUI
import Playlist

struct FolderPlayableRow: View {
    private let playable: Playable
    private let firstLine: String
    private let secondLine: String

    private let imageSize = 30.0
    private let imageSizeSmall = 20.0

    init (playable: Playable, firstLine: String, secondLine: String) {
        self.playable = playable
        self.firstLine = firstLine
        self.secondLine = secondLine
    }
    
    var body: some View {
        // let _ = Self._printChanges ()
        HStack (spacing: 3) {
            playable.playableItem.getImage ()
                .resizable ()
                .frame (width: imageSize, height: imageSize)
                .aspectRatio (contentMode: .fit)
            VStack (alignment: .leading, spacing: 3) {
                Text (firstLine)
                    .foregroundColor (.primary)
                    .font (.body)
                Text (secondLine)
                    .foregroundColor (.secondary)
                    .font (Font.custom ("OpenSans-Bold", size: 15))
            } // VStack
        } // HStack
    } // Body View
}

#Preview {
    let allPlaylist = try! getAllPlaylist ()
    let playable = allPlaylist.getPlayables ()![0]
    
    let fileURL = playable.playableItem.url
    let fileName = fileURL?.deletingPathExtension ().lastPathComponent ?? ""
    FolderPlayableRow (playable: playable, firstLine: playable.playableItem.getTitle (), secondLine: fileName)
}


