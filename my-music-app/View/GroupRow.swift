//
//  GroupRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/9/24.
//

import SwiftUI
import Playlist

struct GroupRow: View {
    @ObservedObject private var playablesManager: PlayablesManager
    private let listPlayable: ListPlayable
    private let groupBy: GroupBy
    
    // filterText is only used to reupdate GroupRow correctly when filterText changes
    @State private var filterText: String
    private let buttonIconSize = 10.0

    init (playablesManager: PlayablesManager, listPlayable: ListPlayable, groupBy: GroupBy, filterText: String) {
        self.playablesManager = playablesManager
        self.listPlayable = listPlayable
        self.groupBy = groupBy
        self.filterText = filterText
    }
    
    var body: some View {
        // let _ = Self._printChanges ()
        HStack (spacing: 3) {
            if groupBy == .Album {
                listPlayable.playable.playableItem.getImage ()
                    .resizable ()
                    .frame (width: 40, height: 40)
                    .aspectRatio (contentMode: .fit)
            }
            VStack (alignment: .leading) {
                Text (getGroupByText (groupBy: groupBy, listPlayable: listPlayable))
                    .font (.headline)
                    .bold ()
                if groupBy == .Album {
                    Text (getSecondLine (listPlayable: listPlayable))
                        .font (Font.custom ("OpenSans-Bold", size: 15))
                }
            }
            Spacer ()
            Button (action: { // Expand
                guard let listPlayableGroup = listPlayable.listPlayableGroup else { return }
                playablesManager.toggleExpansion (listPlayableGroup: listPlayableGroup, propagateChange: true)
            }) {
                Image (systemName: isExpanded (listPlayableGroup: listPlayable.listPlayableGroup) ? "chevron.down" : "chevron.up")
                    .resizable ()
                    .frame (width: buttonIconSize, height: buttonIconSize)
                    .padding(.leading)
            }
        } // HStack
    } // View
    
    private func getGroupByText (groupBy: GroupBy, listPlayable: ListPlayable) -> String {
        var propertyValue = listPlayable.groupByPropertyValue
        if propertyValue == nil || propertyValue == "" {
            propertyValue = "None"
        }
        if groupBy == .Automatic {
            return "\(propertyValue!)"
        } else {
            let groupByValue = groupBy.rawValue
            return "\(groupByValue): \(propertyValue!)"
        }
    }
    
    private func getSecondLine (listPlayable: ListPlayable) -> String {
        let propertyValue = listPlayable.playable.playableItem.getProperty (property: .AlbumArtist)
        return propertyValue ?? ""
    }

    
    private func isExpanded (listPlayableGroup: ListPlayableGroup?) -> Bool {
        guard let listPlayableGroup else { return false }
        return listPlayableGroup.isExpanded
    }
} // Body View

#Preview {
    if let appContext = my_music_appApp.appContext {
        let playablesManager = appContext.playablesManager
        let allPlaylist = try! getAllPlaylist ()
        let playable = allPlaylist.getPlayables ()![0]
        let listPlayable = ListPlayable (positionID: 0, playable: playable)
        GroupRow (playablesManager: playablesManager, listPlayable: listPlayable, groupBy: GroupBy.Album, filterText: "")
    }
}
