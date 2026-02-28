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
    @State var currentAudioModeString: String
    @State var currentAudioOutputString: String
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
        self.currentAudioModeString = settings.audioModeModel.currentAudioMode.rawValue
        self.currentAudioOutputString = settings.audioOutputModel.currentAudioOutput.rawValue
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
                    AudioModePicker (audioModeModel: settings.audioModeModel, currentAudioModeString: $currentAudioModeString)
                        .onChange (of: currentAudioModeString) {
                            settings.set (currentAudioModeString: currentAudioModeString, propagateChange: true)
                        }
                }
                footer: { Text ("Choose your audio mode.") }

                Section {
                    AudioOutputPicker (audioOutputModel: settings.audioOutputModel, currentAudioOutputString: $currentAudioOutputString)
                        .onChange (of: currentAudioOutputString) {
                            settings.set (currentAudioOutputString: currentAudioOutputString, propagateChange: true)
                        }
                }
                footer: { Text ("Choose your audio output.") }
                Section {
                    GroupByPicker (groupByModel: settings.groupByModel, currentGroupByString: $currentGroupByString)
                        .onChange (of: currentGroupByString) {
                            settings.set (currentGroupByString: currentGroupByString, propagateChange: true)
                        }
                }
                footer: { Text ("Choose how songs are grouped.") }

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
                footer: { Text ("Songs Shuffle Amount =  \(getSortShuffleLevel ()) (\(sortShuffleFactor, specifier: "%.2f"))") }

                Section {
                    Toggle ("Prefer Liked over Disliked", isOn: $prioritizeLikeDislike)
                }
                footer: { Text ("When enabled, liked songs appear higher; disliked songs appear lower.") }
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
                    HStack {
                        Text ("AirPlay")
                        AirPlayButton ()
                            .imageScale(.large)
                            .frame(alignment: .trailing)
                    }
                }
                Section {
                    VStack (alignment: .leading) {
                        Toggle ("Enable Diagnostics Logs", isOn: $logDiagnostics)
                            .onChange (of: logDiagnostics) {
                                settings.set (logDiagnostics: logDiagnostics)
                                hasLogFile = settings.persistentLog.logFileExists ()
                            }
                        HStack() {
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
}
#Preview {
    let settings = PlaylistSettings.shared ()
    SettingsView (settings: settings)
}

