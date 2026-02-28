//
//  AudioOutputPicker.swift
//  my-music-app
//
//  Created by Deepak Malkan on 2/28/26.
//

import SwiftUI
import Playlist

struct AudioOutputPicker: View {
    @ObservedObject var audioOutputModel: AudioOutputModel
    @Binding var currentAudioOutputString: String
    
    var body: some View {
        Picker (selection: $currentAudioOutputString, label: Text("Audio Output:")) {
            ForEach (audioOutputModel.audioOutputList) { audioMode in
                Text (audioMode.rawValue).tag (audioMode.rawValue)
            }
        }
    }
}

#Preview {
    @Previewable @State var currentAudioOutputString = "Speaker"
    let audioOutputModel = AudioOutputModel.load ()
    AudioOutputPicker (audioOutputModel: audioOutputModel, currentAudioOutputString: $currentAudioOutputString)
}
