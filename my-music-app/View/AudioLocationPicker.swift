//
//  AudioLocationPicker.swift
//  my-music-app
//
//  Created by Deepak Malkan on 2/25/26.
//

import SwiftUI
import Playlist

struct AudioLocationPicker: View {
    @ObservedObject var audioLocationModel: AudioLocationModel
    @Binding var currentAudioLocationString: String
    
    var body: some View {
        Picker (selection: $currentAudioLocationString, label: Text("User Location")) {
            ForEach (audioLocationModel.audioLocationList) { audioLocation in
                Text (audioLocation.rawValue).tag (audioLocation.rawValue)
            }
        }
    }
}

#Preview {
    @Previewable @State var currentAudioLocationString = "Name"
    let audioLocationModel = AudioLocationModel.load ()
    AudioLocationPicker (audioLocationModel: audioLocationModel, currentAudioLocationString: $currentAudioLocationString)
}
