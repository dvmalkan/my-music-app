//
//  SettingsView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/13/24.
//
import SwiftUI
import Playlist

enum AppearanceStyle {
    case dark, light, auto
}
struct SettingsView: View {
    @State var settings: PlaylistSettings
    
    init (settings: PlaylistSettings) {
        self.settings = settings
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
                
                Toggle ("Auto Start", isOn: $settings.autoStart)
                    .padding (.trailing)
                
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
    let settings = PlaylistSettings ()
    SettingsView (settings: settings)
}
