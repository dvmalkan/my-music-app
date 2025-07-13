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
    @State var sortShuffleFactor: Double

    init (settings: PlaylistSettings) {
        self.settings = settings
        self.autoStart = settings.autoStart
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue
        self.sortShuffleFactor = settings.sortShuffleFactor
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
                
                Section {
                    Slider (value: $sortShuffleFactor, in: 0...1, step: 0.01) {
                    } minimumValueLabel: {
                        Text ("0")
                    } maximumValueLabel: {
                        Text ("1")
                    }
                }
                header: { Text ("Sort Shuffle Factor =  \(sortShuffleFactor, specifier: "%.2f")") }
                footer: { Text ("Amount of Shuffle applied to Sort Order. 0 = Low Shuffle, 1 = High Shuffle") }
                .onChange (of: sortShuffleFactor) {
                    settings.set (sortShuffleFactor: sortShuffleFactor)
                }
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
