//
//  PlayableProgressBar.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/4/24.
//

import SwiftUI
import Playlist

struct PlayableProgressBar : View {
    @Binding var selection: ListPlayable?
    @Binding var isPlaying: Bool
    let playerContext: PlayerContext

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
        if selection != nil {
            return selection!.playable.getDuration (playerContext: playerContext)
        }
        return 0
    }
    
    private func getSliderValue () -> Float {
        if (selection == nil) {
            return 0.0
        }

        let currentTime = selection!.playable.getCurrentTime (playerContext: playerContext)
        let duration = selection!.playable.getDuration (playerContext: playerContext)
        
        let value = Float (currentTime) / Float (duration)
        return value
    }
    
    private func playAt (atTime: Double) {
        if selection != nil {
            selection!.playable.playAt (atTime: atTime, playerContext: playerContext)
        }
    }
    
    private func setTimeStrings () {
        let formatter = DateComponentsFormatter ()
        
        let current: TimeInterval = getCurrentTime ()
        let currentString = formatter.string (from: current)
        currentTimeString = currentString != nil ? currentString! : ""
        
        let duration: TimeInterval = getDuration ()
        let durationString = formatter.string (from: duration)
        durationTimeString = durationString != nil ? durationString! : ""
    }
    
    func getCurrentTime () -> TimeInterval {
        if selection != nil {
            return selection!.playable.getCurrentTime (playerContext: playerContext)
        }
        return 0
    }

}

#Preview {
}
