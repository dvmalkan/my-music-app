//
//  SettingsView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/13/24.
//
import SwiftUI
import Playlist
import MyUtilLib

struct SettingsView: View {
    private struct IdentifiableURL: Identifiable {
        let id = UUID()
        let url: URL
    }

    @State var settings: PlaylistSettings
    @State var currentGroupByString: String
    @State var sortShuffleFactor: Double
    @State var prioritizeLikeDislike: Bool
    @State var loadAppleMusic: Bool
    @State var showAlert: Bool = false
    @State var logDiagnostics: Bool
    @State private var persistentLogURL: IdentifiableURL?
    @State private var hasLogFile: Bool = false

    init (settings: PlaylistSettings) {
        self.settings = settings
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue
        self.sortShuffleFactor = settings.sortShuffleFactor
        self.prioritizeLikeDislike = settings.prioritizeLikeDislike
        self.loadAppleMusic = settings.loadAppleMusic
        self.logDiagnostics = settings.logDiagnostics
    }

    var body: some View {
        VStack {
            Text ("Settings")
                .font (.title)
            List {
                Section {
                    GroupByPicker (groupByModel: settings.groupByModel, currentGroupByString: $currentGroupByString)
                        .onChange (of: currentGroupByString) {
                            settings.set (currentGroupByString: currentGroupByString, propagateChange: true)
                        }
                }
                header: { Text ("Group By")}
                footer: { Text ("Select Group By Property to organize Music Items")}
                
                Section {
                    Slider (value: $sortShuffleFactor, in: 0...1, step: 0.33) {
                    }
                        minimumValueLabel: { Text ("0") }
                        maximumValueLabel: { Text ("1") }
                        .onChange (of: sortShuffleFactor) {
                            if sortShuffleFactor == 0.99 { sortShuffleFactor = 1.0 }
                            settings.set (sortShuffleFactor: sortShuffleFactor)
                        }
                }
                header: { Text ("Songs Shuffle Level =  \(getSortShuffleLevel ()) (\(sortShuffleFactor, specifier: "%.2f"))") }
                footer: { Text ("Shuffle applied to Songs Order. 0 = None, 1 = High") }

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
                    footer: {
                        if settings.currentLoadAppleMusic == loadAppleMusic {
                            Text ("If set, then load Apple Music Songs in Library.")
                        } else {
                            Text ("Change in setting will take effect on next app launch.")
                        }
                    }
                        .onChange (of: loadAppleMusic) {
                            settings.set (loadAppleMusic: loadAppleMusic)
                            if settings.currentLoadAppleMusic != loadAppleMusic {
                                showAlert = true
                            }
                        }
                        .alert ("App Restart Required", isPresented: $showAlert) {
                            Button ("OK", role: .cancel) { }
                        } message: {
                            Text ("Change in 'Load Apple Music Songs' setting will take effect on next app launch.")
                        }
                        
                }
                
                Section {
                    HStack(alignment: .center) {
                        Text("AirPlay")
                        Spacer()
                        AirPlayButton()
                            .imageScale(.large)
                            .frame(alignment: .trailing)
                    }
                }
                Section {
                    VStack (alignment: .leading) {
                        Toggle ("Log Diagnostics Data", isOn: $logDiagnostics)
                            .onChange (of: logDiagnostics) {
                                settings.set (logDiagnostics: logDiagnostics)
                                hasLogFile = settings.persistentLog.logFileExists ()
                            }
                        HStack() {
                            Button ("Share Log File", systemImage: "square.and.arrow.up") {
                                let url = settings.persistentLog.fileURL
                                persistentLogURL = IdentifiableURL (url: url)
                            }
                            .buttonStyle(.bordered)
                            .frame(maxWidth: .infinity)
                            .sheet (item: $persistentLogURL) { identifiable in
                                ShareSheet (url: identifiable.url)
                            }

                            Button ("Clear", systemImage: "trash", role: .destructive) {
                                settings.persistentLog.clearLogFile ()
                                hasLogFile = settings.persistentLog.logFileExists ()
                            }
                            .buttonStyle(.bordered)
                            }
                        .disabled(!hasLogFile)
                        .opacity (hasLogFile ? 1.0 : 0.4)
                    }
                } header: { Text ("Diagnostics Data") }
                
                Section {
                    HStack {
                        Text ("Version")
                        Spacer()
                        Text ("0.1")
                    }
                } header: { Text("ABOUT") }
            }
            .onAppear { hasLogFile = settings.persistentLog.logFileExists () }
        }
    }
    
    private func getSortShuffleLevel () -> String {
        if sortShuffleFactor == 0.0 { return "None" }
        if sortShuffleFactor <= 0.33 { return "Low" }
        if sortShuffleFactor <= 0.66 { return "Medium" }
        return "High"
    }
}
#Preview {
    let settings = PlaylistSettings.shared ()
    SettingsView (settings: settings)
}

