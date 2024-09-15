//
//  MusicPlayerProgressBar.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/6/24.
//

import SwiftUI
import AVKit

public struct MusicPlayerProgressBar: UIViewRepresentable {

    var musicPlayer: MusicPlayer
    @Binding var sliderValueUser: Float;
    @Binding var sliderValueTimer: Float;

    let slider = UISlider ()
    
    public func makeUIView (context: UIViewRepresentableContext<MusicPlayerProgressBar>) -> UISlider {
        slider.addTarget (
            context.coordinator,
            action: #selector(context.coordinator.changed (slider:)),
            for: .valueChanged
        )
        
        return slider
    }
    
    public func updateUIView (_ uiView: UISlider, context: UIViewRepresentableContext<MusicPlayerProgressBar>) {
        if musicPlayer.isPlaying {
            context.coordinator.activateSliderControl ()
        } else {
            context.coordinator.deactivateSliderControl ()
        }
        
        uiView.setNeedsDisplay ()
    }
    
    public func makeCoordinator () -> Coordinator {
        MusicPlayerProgressBar.Coordinator (musicPlayerProgressBar: self)
    }
    
    public class Coordinator: NSObject {
        var m_musicPlayerProgressBar: MusicPlayerProgressBar
        
        private var myTimer: Timer? = nil
        
        init (musicPlayerProgressBar: MusicPlayerProgressBar) {
            m_musicPlayerProgressBar = musicPlayerProgressBar
        }
        
        @MainActor @objc func changed (slider: UISlider) {
            m_musicPlayerProgressBar.sliderValueUser = slider.value
        }
        
        @MainActor @objc func timerFunc (_ timer: Timer) {
            m_musicPlayerProgressBar.slider.value = m_musicPlayerProgressBar.musicPlayer.getSliderValue ()
            m_musicPlayerProgressBar.sliderValueTimer = m_musicPlayerProgressBar.slider.value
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
