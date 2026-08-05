//
//  PlayableRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI
import Playlist

struct PlayableRow: View {
    @ObservedObject private var playablesManager: PlayablesManager
    private let listPlayable: ListPlayable
    private let groupBy: GroupBy
    private let showInPlaylist: Bool
    
    private let imageSize = 30.0
    private let imageSizeSmall = 20.0

    init (playablesManager: PlayablesManager, listPlayable: ListPlayable, groupBy: GroupBy, showInPlaylist: Bool) {
        self.playablesManager = playablesManager
        self.groupBy = groupBy
        self.listPlayable = listPlayable
        self.showInPlaylist = showInPlaylist
    }
    
    private func getInPlaylist () -> Bool {
        guard let staticPlaylist = self.playablesManager.basePlaylist as? StaticPlaylist else {
            return false
        }
        let hasPlayable = staticPlaylist.hasPlayable (playable: self.listPlayable.playable)
        return hasPlayable
    }

    private func getFirstLine () -> String {
        let baseLine = "\(listPlayable.playable.playableItem.getTitle ())\(getDRMLabel (listPlayable))\(getIsLikedLabel (listPlayable))"
        guard let secondaryValue = listPlayable.groupByPropertySecondaryValue else {
            return baseLine
        }
        return "\(secondaryValue). \(baseLine)"
    }
    
    private func getDRMLabel (_ listPlayable: ListPlayable) -> String {
        if listPlayable.playable.playableItem as? MediaControllerPlayableItem != nil {
            return " 🔒"
        } else {
            return ""
        }
    }
    
    private func getIsLikedLabel (_ listPlayable: ListPlayable) -> String {
        if let isLikedValue = listPlayable.playable.playableItem.getProperty (property: .Like), let isLiked = isLikedValue.bool {
            if isLiked {
                return " 👍"
            }
        }
        if let isDislikedValue = listPlayable.playable.playableItem.getProperty (property: .Dislike), let isDisliked = isDislikedValue.bool {
            if isDisliked {
                return " 👎"
            }
        }
            
        return ""
    }

    private func getSecondLine () -> String {
        let playableItem = listPlayable.playable.playableItem
        guard let propValue = playableItem.getProperty (property: self.groupBy == .Artist ? .Album : .Artist) else {
            return "none"
        }
        return propValue
    }
    
    private func isSelectedPlaylistReadOnly () -> Bool {
        return playablesManager.basePlaylist.isReadOnly
    }
    
    var body: some View {
        // let _ = Self._printChanges ()
        HStack (spacing: 3) {
            listPlayable.playable.playableItem.getImage ()
                .resizable ()
                .frame (width: groupBy == .Album ?  imageSizeSmall : imageSize, height: groupBy == .Album ? imageSizeSmall : imageSize)
                .aspectRatio (contentMode: .fit)
            // Below overlay code extracted from: https://medium.com/@jackvanderpump/how-to-detect-is-an-element-is-visible-in-swiftui-9ff58ca72339
                .overlay (LazyVStack {
                    Color.clear
                        .onAppear {
                            listPlayable.isVisible = true
                        }
                        .onDisappear {
                            listPlayable.isVisible = false
                        }
                })
            VStack (alignment: .leading, spacing: 3) {
                Text (getFirstLine ())
                    .foregroundColor (.primary)
                    .font (.body)
                Text (getSecondLine ())
                    .foregroundColor (.secondary)
                    // .font (.callout)
                    .font (Font.custom ("OpenSans-Bold", size: 15))
            } // VStack
            Spacer ()
            if showInPlaylist {
                Button (action: {
                    if isSelectedPlaylistReadOnly () { return }
                    guard let playlist = playablesManager.basePlaylist as? StaticPlaylist else { return }
                    let inPlaylist = getInPlaylist ()
                    if !inPlaylist {
                        playlist.addPlayable (playable: listPlayable.playable)
                    } else {
                        playlist.removePlayable (playable: listPlayable.playable)
                    }
                }) {
                    Image (systemName: getInPlaylist () ? "checkmark" : "plus.circle")
                        .resizable ()
                        .frame (width: 15, height: 15)
                        .foregroundStyle (.red)
                }
                .disabled (isSelectedPlaylistReadOnly ())
            }
        } // HStack
    } // Body View
}

#Preview {
    if let appContext = my_music_appApp.appContext {
        let playablesManager = appContext.playablesManager
        let allPlaylist = try! getAllPlaylist ()
        let playable = allPlaylist.getPlayables ()![0]
        let listPlayable = ListPlayable (positionID: 0, playable: playable)
        PlayableRow (playablesManager: playablesManager, listPlayable: listPlayable, groupBy: .Automatic, showInPlaylist: true)
    }
}
