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
    @State var currentAudioLocationString: String
    @State var currentSpeakerTypeString: String
    @State var sortShuffleFactor: Double
    @State var eqBassBoost: Float
    @State var eqVocalBoost: Float
    @State var eqTrebleBoost: Float
    @State var prioritizeLikeDislike: Bool
    @State var prioritizePlayHistory: Bool
    @State var loadAppleMusic: Bool
    @State var loadSampleDataset: Bool
    @State var showAppleMusicAlert: Bool = false
    @State var showSampleDatasetAlert: Bool = false
    @State var logDiagnostics: Bool
    @State private var persistentLogURL: IdentifiableURL?
    @State private var hasLogFile: Bool = false

    init (settings: PlaylistSettings) {
        self.settings = settings
        self.currentAudioLocationString = settings.audioLocationModel.currentAudioLocation.rawValue
        self.currentSpeakerTypeString = settings.speakerTypeModel.currentSpeakerType.rawValue
        self.sortShuffleFactor = settings.sortShuffleFactor
        self.eqBassBoost = settings.eqBoosts.bass
        self.eqVocalBoost = settings.eqBoosts.vocal
        self.eqTrebleBoost = settings.eqBoosts.treble
        self.prioritizeLikeDislike = settings.prioritizeLikeDislike
        self.prioritizePlayHistory = settings.prioritizePlayHistory
        self.loadAppleMusic = settings.loadAppleMusic
        self.loadSampleDataset = settings.loadSampleDataset
        self.logDiagnostics = settings.logDiagnostics
    }

    var body: some View {
        VStack {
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
                            Button ("Reset", systemImage: "arrow.counterclockwise") {
                                AppLog.info ("Bass Boost Reset")
                                eqBassBoost = 0.0
                            }
                            .labelStyle (.iconOnly)
                            .disabled (eqBassBoost == 0.0)
                            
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
                            Button ("Reset", systemImage: "arrow.counterclockwise") {
                                AppLog.info ("Vocal Boost Reset")
                                eqVocalBoost = 0.0
                            }
                            .labelStyle (.iconOnly)
                            .disabled (eqVocalBoost == 0.0)
                            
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
                            Button ("Reset", systemImage: "arrow.counterclockwise") {
                                AppLog.info ("Treble Boost Reset")
                                eqTrebleBoost = 0.0
                            }
                            .labelStyle (.iconOnly)
                            .disabled (eqTrebleBoost == 0.0)
                            
                            .onChange (of: eqTrebleBoost) {
                                settings.set (eqTrebleBoost: eqTrebleBoost, propagateChange: true)
                            }
                        }
                    } // VStack
                    .buttonStyle (.borderless)
                    
                    VStack {
                        SpeakerTypePicker (speakerTypeModel: settings.speakerTypeModel, currentSpeakerTypeString: $currentSpeakerTypeString)
                            .onChange (of: currentSpeakerTypeString) {
                                settings.set (currentSpeakerTypeString: currentSpeakerTypeString, propagateChange: true)
                            }
                    } // VStack
                    
                    VStack {
                        HStack {
                            Text ("AirPlay")
                            Spacer ()
                            AirPlayButton ()
                                .imageScale (.large)
                            Button ("Detect") {
                                let userInterfaceIdiom = UIDevice.current.userInterfaceIdiom
                                let speakerType = SpeakerType.detect (userInterfaceIdiom: userInterfaceIdiom)
                                self.currentSpeakerTypeString = speakerType.rawValue
                            }
                            .buttonStyle(.bordered)
                        }
                    } // VStack
                } header: {
                    Text ("Audio Controls for non-DRM songs")
                } footer: {
                    Text ("Adjust Audio for non-DRM songs based on User's Location, Speaker Type, etc.")
                }
                
                Section {
                    VStack {
                        Toggle ("Play History", isOn: $prioritizePlayHistory)
                            .onChange (of: prioritizePlayHistory) {
                                settings.set (prioritizePlayHistory: prioritizePlayHistory)
                            }
                        Toggle ("Like/Dislike", isOn: $prioritizeLikeDislike)
                            .onChange (of: prioritizeLikeDislike) {
                                settings.set (prioritizeLikeDislike: prioritizeLikeDislike)
                            }
                    }
                    
                    VStack {
                        HStack {
                            Text ("Shuffle")
                            Slider (value: $sortShuffleFactor, in: 0...1, step: 0.5) {
                            }
                            minimumValueLabel: { Text ("") }
                            maximumValueLabel: { Text ("\(getSortShuffleLabel ())") }
                                .onChange (of: sortShuffleFactor) {
                                    if sortShuffleFactor == 0.99 { sortShuffleFactor = 1.0 }
                                    settings.set (sortShuffleFactor: sortShuffleFactor)
                                }
                        }
                    }
                } header: {
                    Text ("Songs Ordering")
                } footer: {
                    Text ("Control how Songs are ordered.")
                }
                
                if settings.hasAppleMusicSubscription {
                    Section {
                        Toggle ("Load Apple Music Playlists", isOn: $loadAppleMusic)
                    }
                    footer: {
                        if settings.initialLoadAppleMusic == loadAppleMusic {
                            Text ("If set, then load Apple Music Playlists in Library.")
                        } else {
                            Text ("Change in setting will take effect on next app launch.")
                        }
                    }
                    .onChange (of: loadAppleMusic) {
                        settings.loadAppleMusic = loadAppleMusic
                        if settings.initialLoadAppleMusic != loadAppleMusic {
                            showAppleMusicAlert = true
                        }
                    }
                    .alert ("App Restart Required", isPresented: $showAppleMusicAlert) {
                        Button ("OK", role: .cancel) { }
                    } message: {
                        Text ("Change in 'Load Apple Music Songs' setting will take effect on next app launch.")
                    }
                } // if settings.hasAppleMusicSubscription

#if os(iOS) && !targetEnvironment(simulator)
                Section {
                    Toggle ("Load Sample Dataset", isOn: $loadSampleDataset)
                }
                footer: {
                    if settings.initialLoadSampleDataset == loadSampleDataset {
                        Text ("If set, then load Sample Dataset for testing purposes.")
                    } else {
                        Text ("Change in setting will take effect on next app launch.")
                    }
                }
                .onChange (of: loadSampleDataset) {
                    settings.loadSampleDataset = loadSampleDataset
                    if settings.initialLoadSampleDataset != loadSampleDataset {
                        showSampleDatasetAlert = true
                    }
                }
                .alert ("App Restart Required", isPresented: $showSampleDatasetAlert) {
                    Button ("OK", role: .cancel) { }
                } message: {
                    Text ("Change in 'Load Sample Dataset' setting will take effect on next app launch.")
                }
#endif
                
                Section {
                    VStack (alignment: .leading) {
                        Toggle ("Enable Diagnostics Logs", isOn: $logDiagnostics)
                            .onChange (of: logDiagnostics) {
                                settings.logDiagnostics = logDiagnostics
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
        }
    }
    
    private func getSortShuffleLabel () -> String {
        if sortShuffleFactor == 0.0 { return "None" }
        if sortShuffleFactor <= 0.5 { return "Smart" }
        return "Full"
    }
    
    private func formatBoost (_ boost: Float) -> String {
        String (format: "%.1f", boost)
    }
}
#Preview {
    let appContext = my_music_appApp.getAppContext ()
    let settings = appContext.playlistSettings
    SettingsView (settings: settings)
}

