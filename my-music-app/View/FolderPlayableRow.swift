//
//  FolderPlayableRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 6/23/26.
//
import SwiftUI
import Playlist

struct FolderPlayableRow: View {
    private let folderPlayablesView: FolderPlayablesView?
    private let playable: Playable

    private let imageSize = 30.0
    private let imageSizeSmall = 20.0

    init (playable: Playable, folderPlayablesView: FolderPlayablesView? = nil) {
        self.playable = playable
        self.folderPlayablesView = folderPlayablesView
    }
    
    private func getFirstLine () -> String {
        guard let folderPlayablesView else { return playable.playableItem.getTitle () }
        return folderPlayablesView.getDisplayTitle (playable: playable)
    }
    
    private func getSecondLine () -> String {
        guard let fileURL = playable.playableItem.url else { return "" }
        let fileName = fileURL.deletingPathExtension ().lastPathComponent
        return fileName
    }
    
    var body: some View {
        // let _ = Self._printChanges ()
        HStack (spacing: 3) {
            playable.playableItem.getImage ()
                .resizable ()
                .frame (width: imageSize, height: imageSize)
                .aspectRatio (contentMode: .fit)
            VStack (alignment: .leading, spacing: 3) {
                Text (getFirstLine ())
                    .foregroundColor (.primary)
                    .font (.body)
                Text (getSecondLine ())
                    .foregroundColor (.secondary)
                    .font (Font.custom ("OpenSans-Bold", size: 15))
            } // VStack
        } // HStack
    } // Body View
}

#Preview {
    let allPlaylist = getAllPlaylist ()
    let playable = allPlaylist.getPlayables ()![0]
    FolderPlayableRow (playable: playable)
}


