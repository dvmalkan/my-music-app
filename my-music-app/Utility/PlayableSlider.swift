//
//  PlayableSlider.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/6/24.
//

#if os(iOS)

import SwiftUI
import AVKit

/// PlayableSlider is a thin layer over UISlider, in order to show the progress of the playing of a Playable
/// It supports a Timer that updates the slider value as the playing progresses.
/// Also supports two binding variables (sliderValueTimer & sliderValueUser) that the caller can react to.
/// The isPlaying var is simply read by the PlayableSlider, and is not modified
public struct PlayableSlider: UIViewRepresentable {

    var getSliderValue: () -> Float
    @Binding var sliderValueUser: Float;
    @Binding var sliderValueTimer: Float;
    @Binding var isPlaying: Bool

    let slider = UISlider ()
    
    public func makeUIView (context: UIViewRepresentableContext<PlayableSlider>) -> UISlider {
        slider.addTarget (
            context.coordinator,
            action: #selector(context.coordinator.changed (slider:)),
            for: .valueChanged
        )
        
        return slider
    }
    
    public func updateUIView (_ uiView: UISlider, context: UIViewRepresentableContext<PlayableSlider>) {
        if isPlaying {
            context.coordinator.activateSliderControl ()
        } else {
            context.coordinator.deactivateSliderControl ()
        }
        
        uiView.setNeedsDisplay ()
    }
    
    public func makeCoordinator () -> Coordinator {
        Self.Coordinator (playableSlider: self)
    }
    
    public class Coordinator: NSObject {
        var playableSlider: PlayableSlider
        
        private var myTimer: Timer? = nil
        
        init (playableSlider: PlayableSlider) {
            self.playableSlider = playableSlider
        }
        
        @MainActor @objc func changed (slider: UISlider) {
            playableSlider.sliderValueUser = slider.value
        }
        
        @MainActor @objc func timerFunc (_ timer: Timer) {
            playableSlider.slider.value = playableSlider.getSliderValue ()
            playableSlider.sliderValueTimer = playableSlider.slider.value
        }
        
        func activateSliderControl () {
            if myTimer != nil {
                return
            }
            myTimer = Timer.scheduledTimer (timeInterval: 1.0, target: self, selector: #selector (self.timerFunc (_:)), userInfo: nil, repeats: true)
        }
        
        func deactivateSliderControl () {
            if myTimer != nil {
                myTimer!.invalidate ()
                myTimer = nil
            }
        }
        
        deinit {
            deactivateSliderControl ()
        }
    }
}

#endif
