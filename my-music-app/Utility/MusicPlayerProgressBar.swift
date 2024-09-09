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
    @Binding var sliderValue: Float;
    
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
        
        updateSliderImages ()
        
        uiView.setNeedsDisplay ()
    }
    
    @MainActor public func updateSliderImages () {
        let formatter = DateComponentsFormatter ()
        
        let current: TimeInterval = musicPlayer.getAudioPlayerCurrentTime ()
        if current != 0 {
            let currentString = formatter.string(from: current)
            slider.minimumValueImage = ImageRenderer (content: Text (currentString!)).uiImage
        }
        else {
            slider.minimumValueImage = nil
        }
        
        let duration: TimeInterval = musicPlayer.getAudioPlayerDuration ()
        if duration != 0 {
            let durationString = formatter.string(from: duration)
            slider.maximumValueImage = ImageRenderer (content: Text (durationString!)).uiImage
        }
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
            m_musicPlayerProgressBar.sliderValue = slider.value
            m_musicPlayerProgressBar.updateSliderImages ()
        }
        
        @MainActor @objc func timerFunc (_ timer: Timer) {
            m_musicPlayerProgressBar.slider.value = m_musicPlayerProgressBar.musicPlayer.getSliderValue ()
            
            m_musicPlayerProgressBar.updateSliderImages ()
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
