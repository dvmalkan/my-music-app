//
//  SettingsView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/13/24.
//
import SwiftUI
import Playlist

struct SettingsView: View {
    @State var settings: PlaylistSettings
    @State var autoStart: Bool
    @State var currentGroupByString: String

    init (settings: PlaylistSettings) {
        self.settings = settings
        self.autoStart = settings.autoStart
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue
    }

    var body: some View {
        VStack {
            Text ("Settings")
                .font (.title)
            List {
                Section {
                    GroupByPicker (groupByModel: settings.groupByModel, currentGroupByString: $currentGroupByString)
                        .onChange (of: currentGroupByString) {
                            settings.groupByModel.setCurrentFrom (rawValue: currentGroupByString, propagateChange: true)
                            // playablesManager.set (groupBy: settings.groupByModel.currentGroupBy, propagateChange: true)
                        }
                }
                header: { Text ("Group By")}
                footer: { Text ("Select Group By Property to organize Music Items")}
                
                Toggle ("Auto Start", isOn: $autoStart)
                    .padding (.trailing)
                    .onChange (of: autoStart) {
                        settings.set (autoStart: autoStart)
                    }
                
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("0.1")
                    }
                } header: { Text("ABOUT") }
            }
        }
    }
}
#Preview {
    let settings = PlaylistSettings.shared ()
    SettingsView (settings: settings)
}
