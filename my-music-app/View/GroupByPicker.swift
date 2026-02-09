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
        Picker (selection: $currentGroupByString, label: Text("Group Songs by ..")) {
            ForEach (groupByModel.groupByList) { groupBy in
                Text (groupBy.rawValue).tag (groupBy.rawValue)
            }
        }
    }
    
    // private func getGroupByText (groupBy: GroupBy) -> String {
}

#Preview {
    @Previewable @State var currentGroupByString = "Name"
    let groupByModel = GroupByModel.load ()
    GroupByPicker (groupByModel: groupByModel, currentGroupByString: $currentGroupByString)
}
