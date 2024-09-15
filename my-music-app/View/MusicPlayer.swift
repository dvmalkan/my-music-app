//
//  MusicPlayer.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI
import AVKit

struct MusicPlayer: View {
    @State private var selection: PlayableItem?
    
    @State var isPlaying : Bool = false

    @State var sliderValueUser: Float = 0
    @State var sliderValueTimer: Float = 0
    @State var currentTimeString: String = ""
    @State var durationTimeString: String = ""

    private let playableList = MusicData.get ().playableList
    private let speechSynthesizerHandler = SpeechSynthesizerHandler ()
    @State private var musicPlayerObserver: MusicPlayerObserver?

    var body: some View {

        VStack {
            HStack {
                Text ("Play")
                    .font (.system (size: 45))
                    .fontWeight(.bold)
            }
            
            List (playableList, id: \.self, selection: $selection) { playableItem in
                MusicItemRow (playableItem: playableItem)
                }
            .onChange (of: selection) {
                if selection != nil {
                    if musicPlayerObserver == nil {
                        musicPlayerObserver = MusicPlayerObserver (musicPlayer: self)
                    }
                    print ("On Change selection = \(selection!)")
                    playSelection ()
                    selection!.addObserver (observer: musicPlayerObserver!)
                }
            }
            
            HStack {
                Spacer ()
                Button (action: {
                    if isPlaying {
                        pauseSelection ()
                    } else {
                        playSelection ()
                    }
                }) {
                    Image (systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .resizable()
                        .frame (width: 50, height: 50)
                }
                Button (action: {
                    playNext ()
                }) {
                    Image (systemName: "forward.circle.fill")
                        .resizable ()
                        .frame (width: 50, height: 50)
                }
                Spacer ()
            }
            HStack {
                Text (currentTimeString)
                    .padding ()
                MusicPlayerProgressBar (getSliderValue: getSliderValue, sliderValueUser: $sliderValueUser, sliderValueTimer: $sliderValueTimer, isPlaying: $isPlaying)
                    .padding ()
                    .onChange (of: sliderValueUser) {
                        let duration = getDuration ()
                        let atTime = duration * Double (sliderValueUser)
                        
                        playAt (atTime: atTime)
                        setTimeStrings ()
                    }
                    .onChange (of: sliderValueTimer) {
                        print ("OnChange sliderValueTimer")
                        setTimeStrings ()
                    }
                Text (durationTimeString)
                    .padding ()
            }
        }
        .onDisappear {
            if selection != nil {
                selection!.stop ()
            }
            selection = nil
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
    
    private func updateIsPlaying () {
        isPlaying = selection != nil && selection!.isPlaying ()
    }
    
    private func playSelection () {
        if isPlaying {
            selection!.stop ()
        }
        
        if selection == nil {
            selection = playableList[0]
        }
        
        if (selection != nil) {
            if getCurrentTime() == 0 {
                speechSynthesizerHandler.speak (text: "Playing \(selection!.name)")
            }
            
            selection!.play ()
        }
        updateIsPlaying ()
    }
    
    func playNext () {
        if selection != nil {
            var selectionIndex = selection!.id
            selectionIndex += 1
            
            let count = playableList.count
            if selectionIndex >= count {
                selectionIndex = 0
            }
            
            pauseSelection ()
            selection = playableList[selectionIndex]
        } else {
            print ("Selection is nil")
        }
    }
    
    private func pauseSelection () {
        if selection != nil {
            selection!.pause ()
        }
        updateIsPlaying ()
    }
    
    private func playAt (atTime: Double) {
        if selection != nil {
            selection!.playAt (atTime: atTime)
        }
    }
    
    func getDuration () -> TimeInterval {
        if selection != nil {
            return selection!.getDuration ()
        }
        return 0
    }
    
    func getCurrentTime () -> TimeInterval {
        if selection != nil {
            return selection!.getCurrentTime ()
        }
        return 0
    }
    
    func getSliderValue () -> Float {
        if (selection == nil) {
            return 0.0
        }
        
        let currentTime = selection!.getCurrentTime ()
        let duration = selection!.getDuration ()
        
        let value = Float (currentTime) / Float (duration)
        return value
    }
}

class MusicPlayerObserver: PlayableObserver {
    var musicPlayer: MusicPlayer
    
    init (musicPlayer musicPlayerIn: MusicPlayer) {
        musicPlayer = musicPlayerIn
    }
    
    func playableFinishedPlaying () {
        print ("MusicPlayerObserver:playableFinishedPlaying")
        musicPlayer.playNext ()
    }

}


#Preview {
    MusicPlayer()
}

