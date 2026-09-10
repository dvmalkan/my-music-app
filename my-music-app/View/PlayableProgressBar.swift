//
//  PlayableProgressBar.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/4/24.
//

#if os (iOS)

import SwiftUI
import Playlist

struct PlayableProgressBar : View {
    let playablesManager: PlayablesManager
    @Binding var selection: ListPlayable?
    @Binding var isPlaying: Bool

    @State var currentTimeString: String = ""
    @State var sliderValueTimer: Float = 0.0
    @State var sliderValueUser: Float = 0.0
    @State var durationTimeString: String = ""

    var body: some View {
        HStack {
            Text (currentTimeString)
                .padding (.leading)
            PlayableSlider (getSliderValue: getSliderValue, sliderValueUser: $sliderValueUser, sliderValueTimer: $sliderValueTimer, isPlaying: $isPlaying)
                .onChange (of: sliderValueUser) {
                    let duration = getDuration ()
                    let atTime = duration * Double (sliderValueUser)
                    
                    playAt (atTime: atTime)
                    setTimeStrings ()
                }
                .onChange (of: sliderValueTimer) {
                    setTimeStrings ()
                }
            Text (durationTimeString)
                .padding (.trailing)
        }
    }
    
    private func getDuration () -> TimeInterval {
        guard let selection else {
            return 0.0
        }
        
        return selection.playable.getDuration ()
    }
    
    private func getSliderValue () -> Float {
        guard let selection else {
            return 0.0
        }

        let duration = selection.playable.getDuration ()
        guard duration > 0, duration.isFinite else {
            return 0.0
        }

        let currentTime = selection.playable.getCurrentTime (playContext: playablesManager.playContext)

        let value = Float (currentTime / duration)
        if !value.isFinite {
        }

        return value.isFinite ? value : 0.0
    }
    
    private func playAt (atTime: Double) {
        playablesManager.playAt (atTime: atTime)
    }
    
    private func setTimeStrings () {
        let formatter = DateComponentsFormatter ()

        let current = getCurrentTime ()
        currentTimeString = current.isFinite ? (formatter.string(from: current) ?? "") : "0"

        let duration = getDuration ()
        durationTimeString = duration.isFinite ? (formatter.string(from: duration) ?? "") : "1"
    }
    
    func getCurrentTime () -> TimeInterval {
        guard let selection else { return 0 }
        return selection.playable.getCurrentTime (playContext: playablesManager.playContext)
    }
} // PlayableProgressBar

#Preview {
}

#endif
