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
    @State var currentAudioLocationString: String
    @State var currentSpeakerTypeString: String
    @State var sortShuffleFactor: Double
    @State var eqBassBoost: Float
    @State var eqVocalBoost: Float
    @State var eqTrebleBoost: Float
    @State var prioritizeLikeDislike: Bool
    @State var prioritizePlayHistory: Bool
    @State var loadAppleMusic: Bool
    @State var showAlert: Bool = false
    @State var logDiagnostics: Bool
    @State private var persistentLogURL: IdentifiableURL?
    @State private var hasLogFile: Bool = false

    init (settings: PlaylistSettings) {
        self.settings = settings
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue
        self.currentAudioLocationString = settings.audioLocationModel.currentAudioLocation.rawValue
        self.currentSpeakerTypeString = settings.speakerTypeModel.currentSpeakerType.rawValue
        self.sortShuffleFactor = settings.sortShuffleFactor
        self.eqBassBoost = settings.eqBoosts.bass
        self.eqVocalBoost = settings.eqBoosts.vocal
        self.eqTrebleBoost = settings.eqBoosts.treble
        self.prioritizeLikeDislike = settings.prioritizeLikeDislike
        self.prioritizePlayHistory = settings.prioritizePlayHistory
        self.loadAppleMusic = settings.loadAppleMusic
        self.logDiagnostics = settings.logDiagnostics
    }

    var body: some View {
        NavigationStack {
            VStack {
                Text ("Settings")
                    .font (.title)
                List {
                    Section {
                        VStack (alignment: .leading) {
                            AudioLocationPicker (audioLocationModel: settings.audioLocationModel, currentAudioLocationString: $currentAudioLocationString)
                                .onChange (of: currentAudioLocationString) {
                                    settings.set (currentAudioLocationString: currentAudioLocationString, propagateChange: true)
                                }
                        }
                            
                        VStack {
                            HStack {
                                Text("Bass Boost")
                                Slider (value: $eqBassBoost, in: -1.0...1.0, step: 0.1) {
                                }
                                minimumValueLabel: { Text ("") }
                                maximumValueLabel: { Text (formatBoost (eqBassBoost)) }
                                    .onChange (of: eqBassBoost) {
                                        settings.set (eqBassBoost: eqBassBoost, propagateChange: true)
                                    }
                            }
                            HStack {
                                Text("Vocal Boost")
                                Slider(value: $eqVocalBoost, in: -1.0...1.0, step: 0.1) {
                                }
                                minimumValueLabel: { Text ("") }
                                maximumValueLabel: { Text (formatBoost (eqVocalBoost)) }
                                    .onChange (of: eqVocalBoost) {
                                        settings.set (eqVocalBoost: eqVocalBoost, propagateChange: true)
                                    }
                            }
                            HStack {
                                Text("Treble Boost")
                                Slider(value: $eqTrebleBoost, in: -1.0...1.0, step: 0.1) {
                                }
                                minimumValueLabel: { Text ("") }
                                maximumValueLabel: { Text (formatBoost (eqTrebleBoost)) }
                                    .onChange (of: eqTrebleBoost) {
                                        settings.set (eqTrebleBoost: eqTrebleBoost, propagateChange: true)
                                    }
                            }
                        }
                        
                        VStack {
                            SpeakerTypePicker (speakerTypeModel: settings.speakerTypeModel, currentSpeakerTypeString: $currentSpeakerTypeString)
                                .onChange (of: currentSpeakerTypeString) {
                                    settings.set (currentSpeakerTypeString: currentSpeakerTypeString, propagateChange: true)
                                }
                        }
                        
                        VStack {
                            HStack {
                                Text ("AirPlay")
                                Spacer ()
                                AirPlayButton ()
                                    .imageScale (.large)
                                Button ("Detect") {
                                    let speakerType = SpeakerType.detect ()
                                    self.currentSpeakerTypeString = speakerType.rawValue
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                    } header: {
                        Text ("Audio for non-DRM songs")
                    } footer: {
                        Text ("Adjust Audio for non-DRM songs based on User's Location, Speaker Type, etc.")
                    }

                    Section {
                        VStack (alignment: .leading) {
                            GroupByPicker (groupByModel: settings.groupByModel, currentGroupByString: $currentGroupByString)
                                .onChange (of: currentGroupByString) {
                                    settings.set (currentGroupByString: currentGroupByString, propagateChange: true)
                                }
                        }
                        
                        VStack {
                            Toggle ("Play History Ordering", isOn: $prioritizePlayHistory)
                                .onChange (of: prioritizePlayHistory) {
                                    settings.set (prioritizePlayHistory: prioritizePlayHistory)
                                }
                            Toggle ("Like/Dislike Ordering", isOn: $prioritizeLikeDislike)
                                .onChange (of: prioritizeLikeDislike) {
                                    settings.set (prioritizeLikeDislike: prioritizeLikeDislike)
                                }
                        }
                        
                        VStack {
                            HStack {
                                Text ("Shuffle")
                                Slider (value: $sortShuffleFactor, in: 0...1, step: 0.33) {
                                }
                                minimumValueLabel: { Text ("") }
                                maximumValueLabel: { Text ("\(getSortShuffleLevel ())") }
                                    .onChange (of: sortShuffleFactor) {
                                        if sortShuffleFactor == 0.99 { sortShuffleFactor = 1.0 }
                                        settings.set (sortShuffleFactor: sortShuffleFactor)
                                    }
                            }
                        }
                    } header: {
                        Text ("Songs")
                    } footer: {
                        Text ("Choose how Songs are grouped and ordered.")
                    }
                    
                    Section {
                        NavigationLink ("Shared Songs") {
                            FolderPlaylistView (folderPlaylist: settings.sharedPlaylist)
                        }
                    } header: {
                        Text ("Shared Songs")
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
                        VStack (alignment: .leading) {
                            Toggle ("Enable Diagnostics Logs", isOn: $logDiagnostics)
                                .onChange (of: logDiagnostics) {
                                    settings.set (logDiagnostics: logDiagnostics)
                                    hasLogFile = AppLog.persistentLogFileExists ()
                                }
                            HStack {
                                Button ("Share Diagnostics", systemImage: "square.and.arrow.up") {
                                    let url = AppFilesAndFolders.shared.logFileURL
                                    persistentLogURL = IdentifiableURL (url: url)
                                }
                                .buttonStyle(.bordered)
                                .frame(maxWidth: .infinity)
                                .sheet (item: $persistentLogURL) { identifiable in
                                    ShareSheet (url: identifiable.url)
                                }

                                Button ("Clear", systemImage: "trash", role: .destructive) {
                                    AppLog.clearPersistentLogFile ()
                                    hasLogFile = AppLog.persistentLogFileExists ()
                                }
                                .buttonStyle(.bordered)
                                }
                            .disabled (!hasLogFile)
                            .opacity (hasLogFile ? 1.0 : 0.4)
                        }
                    }
                    
                    Section {
                        HStack {
                            Text ("App Version")
                            Spacer()
                            Text ("0.1")
                        }
                    }
                }
                .onAppear { hasLogFile = AppLog.persistentLogFileExists () }
                .navigationTitle("Settings")
            }
        }
    }
    
    private func getSortShuffleLevel () -> String {
        if sortShuffleFactor == 0.0 { return "None" }
        if sortShuffleFactor <= 0.33 { return "Low" }
        if sortShuffleFactor <= 0.66 { return "Medium" }
        return "High"
    }
    
    private func formatBoost (_ boost: Float) -> String {
        String (format: "%.1f", boost)
    }
}
#Preview {
    let settings = PlaylistSettings.shared ()
    SettingsView (settings: settings)
}

