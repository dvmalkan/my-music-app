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
    @State var currentGroupByString: String
    @State var sortShuffleFactor: Double
    @State var prioritizeLikeDislike: Bool
    @State var loadAppleMusic: Bool

    init (settings: PlaylistSettings) {
        self.settings = settings
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue
        self.sortShuffleFactor = settings.sortShuffleFactor
        self.prioritizeLikeDislike = settings.prioritizeLikeDislike
        self.loadAppleMusic = settings.loadAppleMusic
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
                header: { Text ("Songs Shuffle Factor =  \(sortShuffleFactor, specifier: "%.2f")") }
                footer: { Text ("Amount of Shuffle applied to Songs Order. 0 = Low Shuffle, 1 = High Shuffle") }
                .onChange (of: sortShuffleFactor) {
                    settings.set (sortShuffleFactor: sortShuffleFactor)
                }
                
                Section {
                    Toggle ("Prioritize Like/Dislike", isOn: $prioritizeLikeDislike)
                }
                footer: { Text ("If true, 'Like' songs will tend to move up in the list, and 'Dislike' songs will tend to move down.") }
                .onChange (of: prioritizeLikeDislike) {
                    settings.set (prioritizeLikeDislike: prioritizeLikeDislike)
                }
                
                if settings.hasAppleMusicSubscription {
                    Section {
                        Toggle ("Load Apple Music Songs", isOn: $loadAppleMusic)
                    }
                    footer: { Text ("If true, load Apple Music Songs in Library.") }
                        .onChange (of: loadAppleMusic) {
                            settings.set (loadAppleMusic: loadAppleMusic)
                        }
                }
                
                Section {
                    HStack {
                        Text ("AirPlay")
                        Spacer ()
                        AirPlayButton ()
                    }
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
