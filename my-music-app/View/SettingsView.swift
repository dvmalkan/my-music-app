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
    @State var currentAudioOutputString: String
    @State var sortShuffleFactor: Double
    @State var audioBoostScale: Float
    @State var audioGroupListening: Bool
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
        self.currentAudioOutputString = settings.audioOutputModel.currentAudioOutput.rawValue
        self.sortShuffleFactor = settings.sortShuffleFactor
        self.audioGroupListening = settings.audioGroupListening
        self.audioBoostScale = settings.audioBoostScale
        self.prioritizeLikeDislike = settings.prioritizeLikeDislike
        self.prioritizePlayHistory = settings.prioritizePlayHistory
        self.loadAppleMusic = settings.loadAppleMusic
        self.logDiagnostics = settings.logDiagnostics
    }

    var body: some View {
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
                        
                        Toggle ("Listening in a Group", isOn: $audioGroupListening)
                            .onChange (of: audioGroupListening) {
                                settings.set (audioGroupListening: audioGroupListening)
                            }

                        HStack {
                            Text("Boost")
                            Slider(value: $audioBoostScale, in: 1...10, step: 1) {
                            }
                            minimumValueLabel: { Text ("") }
                            maximumValueLabel: { Text ("\(audioBoostLabel)") }
                                .onChange (of: audioBoostScale) {
                                    settings.set (audioBoostScale: audioBoostScale, propagateChange: true)
                                }
                        }
                    }
                    AudioOutputPicker (audioOutputModel: settings.audioOutputModel, currentAudioOutputString: $currentAudioOutputString)
                        .onChange (of: currentAudioOutputString) {
                            settings.set (currentAudioOutputString: currentAudioOutputString, propagateChange: true)
                        }
                    
                    HStack {
                        Text ("AirPlay")
                        AirPlayButton ()
                            .imageScale(.large)
                            .frame(alignment: .trailing)
                        Spacer ()
                        Button ("Detect") {
                            let audioOutput = AudioOutput.detect ()
                            self.currentAudioOutputString = audioOutput.rawValue
                        }
                        .buttonStyle(.bordered)
                    }
                } header: {
                    Text ("Audio")
                } footer: {
                    Text ("Control Audio based on Location, Speaker type, etc.")
                }

                Section {
                    VStack (alignment: .leading) {
                        GroupByPicker (groupByModel: settings.groupByModel, currentGroupByString: $currentGroupByString)
                            .onChange (of: currentGroupByString) {
                                settings.set (currentGroupByString: currentGroupByString, propagateChange: true)
                            }
                        
                        Toggle ("Play History Ordering", isOn: $prioritizePlayHistory)
                            .onChange (of: prioritizePlayHistory) {
                                settings.set (prioritizePlayHistory: prioritizePlayHistory)
                            }
                        Toggle ("Like/Dislike Ordering", isOn: $prioritizeLikeDislike)
                            .onChange (of: prioritizeLikeDislike) {
                                settings.set (prioritizeLikeDislike: prioritizeLikeDislike)
                            }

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
                    Text ("Control how Songs are grouped and ordered.")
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
                                hasLogFile = settings.persistentLog.logFileExists ()
                            }
                        HStack {
                            Button ("Share Diagnostics", systemImage: "square.and.arrow.up") {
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
                }
                
                Section {
                    HStack {
                        Text ("App Version")
                        Spacer()
                        Text ("0.1")
                    }
                }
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
    
    private var audioBoostLabel: String { "\(Int(audioBoostScale))x" }
}
#Preview {
    let settings = PlaylistSettings.shared ()
    SettingsView (settings: settings)
}

