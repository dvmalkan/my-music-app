//
//  AudioModePicker.swift
//  my-music-app
//
//  Created by Deepak Malkan on 2/25/26.
//

import SwiftUI
import Playlist

struct AudioModePicker: View {
    @ObservedObject var audioModeModel: AudioModeModel
    @Binding var currentAudioModeString: String
    
    var body: some View {
        Picker (selection: $currentAudioModeString, label: Text("Audio Mode for:")) {
            ForEach (audioModeModel.audioModeList) { audioMode in
                Text (audioMode.rawValue).tag (audioMode.rawValue)
            }
        }
    }
}

#Preview {
    @Previewable @State var currentAudioModeString = "Name"
    let audioModeModel = AudioModeModel.load ()
    AudioModePicker (audioModeModel: audioModeModel, currentAudioModeString: $currentAudioModeString)
}
