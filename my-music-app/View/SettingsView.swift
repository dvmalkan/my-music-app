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
    
    init (settings: PlaylistSettings) {
        self.settings = settings
        self.autoStart = settings.autoStart
    }

    var body: some View {
        VStack {
            Text ("Settings")
                .font (.title)
            List {
                Section {
                    GroupByMultiPicker (groupByModel: settings.groupByModel)
                }
                header: { Text ("Group By")}
                footer: { Text ("Select Group By Properties to organize Music Items")}
                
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
    let settings = PlaylistSettings.sharedInit ()
    SettingsView (settings: settings)
}
