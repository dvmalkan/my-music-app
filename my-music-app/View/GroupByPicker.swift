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
    
    private func isSelected (selectedGroupBy: SelectedGroupBy) -> Bool {
        // print ("Checking isSelected for \(selectedGroupBy.item.rawValue), isSelected = \(selectedGroupBy.isSelected)")
        return selectedGroupBy.isSelected
    }
    
    var body: some View {
        Picker (selection: $currentGroupByString, label: Text("Group By")) {
            ForEach (groupByModel.selectedGroupByList) { selectedGroupBy in
                if isSelected (selectedGroupBy: selectedGroupBy) {
                    Text (selectedGroupBy.item.rawValue).tag (selectedGroupBy.item.rawValue)
                }
            }
        }
        .pickerStyle (.segmented)
    }
}

#Preview {
    @Previewable @State var currentGroupByString = "Name"
    let groupByModel = GroupByModel.load ()
    GroupByPicker (groupByModel: groupByModel, currentGroupByString: $currentGroupByString)
}
