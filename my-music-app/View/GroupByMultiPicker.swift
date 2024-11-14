//
//  GroupByMultiPicker.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/14/24.
//

import SwiftUI
import Playlist

struct GroupByMultiPicker: View {
    @ObservedObject var groupByModel: GroupByModel
    let buttonIconSize = 15.0
    
    var body: some View {
        // let _ = Self._printChanges ()
        ForEach (groupByModel.selectedGroupByList, id: \.self) { selectedGroupBy in
            Button (action: {
                selectedGroupBy.isSelected.toggle ()
                groupByModel.broadcastChange ()
            }) {
                HStack {
                    Text (selectedGroupBy.item.rawValue)
                    Spacer ()
                    if selectedGroupBy.isSelected {
                        Image (systemName: "checkmark")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                }
            }
            .disabled (selectedGroupBy.item == groupByModel.currentGroupBy)
        }
    }
}

#Preview {
    let groupByModel = GroupByModel.load ()
    GroupByMultiPicker (groupByModel: groupByModel)
}

