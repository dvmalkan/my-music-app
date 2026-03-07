//
//  SpeakerTypePicker.swift
//  my-music-app
//
//  Created by Deepak Malkan on 2/28/26.
//

import SwiftUI
import Playlist

struct SpeakerTypePicker: View {
    @ObservedObject var speakerTypeModel: SpeakerTypeModel
    @Binding var currentSpeakerTypeString: String
    
    var body: some View {
        Picker (selection: $currentSpeakerTypeString, label: Text("Speaker Type")) {
            ForEach (speakerTypeModel.speakerTypeList) { speakerType in
                Text (speakerType.rawValue).tag (speakerType.rawValue)
            }
        }
    }
}

#Preview {
    @Previewable @State var currentSpeakerTypeString = "Speaker"
    let speakerTypeModel = SpeakerTypeModel.load ()
    SpeakerTypePicker (speakerTypeModel: speakerTypeModel, currentSpeakerTypeString: $currentSpeakerTypeString)
}
