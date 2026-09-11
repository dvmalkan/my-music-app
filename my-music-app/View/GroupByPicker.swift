//
//  GroupByPicker.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/14/24.
//
import SwiftUI
import Playlist

struct GroupByPicker: View {
    @ObservedObject var groupByModel: GroupByModel
    @Binding var currentGroupByString: String
    
    var body: some View {
        /*
        Picker (selection: $currentGroupByString, label: Label ("Group by", systemImage: "rectangle.3.group")) {
            ForEach (groupByModel.groupByList) { groupBy in
                Text (groupBy.rawValue).tag (groupBy.rawValue)
            }
        }
         */
        Menu {
            ForEach(GroupBy.allCases) { groupBy in
                Button {
                    currentGroupByString = groupBy.rawValue
                    // perform SetGroupBySettingsAction...
                } label: {
                    if groupBy.rawValue == currentGroupByString {
                        Label (groupBy.rawValue, systemImage: "checkmark")
                    } else {
                        Text (groupBy.rawValue)
                    }
                }
            }
        } label: {
            HStack (spacing: 4) {
                Text ("Group By:")
                Text (currentGroupByString)
                Image (systemName: "chevron.up.chevron.down")
            }
        }
    }
}

#Preview {
    @Previewable @State var currentGroupByString = "Name"
    let groupByModel = GroupByModel.load ()
    GroupByPicker (groupByModel: groupByModel, currentGroupByString: $currentGroupByString)
}
