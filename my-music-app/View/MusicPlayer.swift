//
//  MusicPlayer.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI
import AVKit

struct MusicPlayer: View {
    @State private var selection: MusicItem?
    
    @State var audioPlayer: AVAudioPlayer?
    @State var audioPlayerHandler: AudioPlayerHandler?
    @State var isPlaying : Bool = false

    @State var sliderValue: Float = 0

    private let musicList = MusicData ().musicList
    private let speechSynthesizerHandler = SpeechSynthesizerHandler ()

    var body: some View {

        VStack {
            HStack {
                Text ("Play")
                    .font (.system (size: 45))
                    .fontWeight(.bold)
            }
            
            List (musicList, id: \.self, selection: $selection) { musicItem in
                MusicItemRow (musicItem: musicItem)
                }
            .onChange (of: selection) {
                print ("On Change selection = \(selection!)")
                playSelection (getNewAudioPlayer: true)
                }
            
            HStack {
                Spacer ()
                Button (action: {
                    if isPlaying {
                        pauseSelection ()
                    } else {
                        playSelection (getNewAudioPlayer: false)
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
            MusicPlayerProgressBar (musicPlayer: self, sliderValue: $sliderValue)
                .padding ()
                .onChange (of: sliderValue) {
                    let duration = getAudioPlayerDuration ()
                    let atTime = duration * Double (sliderValue)
                    
                    print ("New Play At value = \(atTime)")
                    playAt (atTime: atTime)
                }
        }
        .onDisappear {
            print ("Top Level VStack Disappeared")
            if audioPlayer != nil {
                audioPlayer!.stop ()
            }
            audioPlayer = nil
        }
    }
    
    private func updateIsPlaying () {
        isPlaying = audioPlayer != nil && audioPlayer!.isPlaying
    }
    
    private func playSelection (getNewAudioPlayer: Bool) {
        if isPlaying {
            audioPlayer!.stop ()
        }
        
        if selection == nil {
            selection = musicList[0]
        }
        
        if getNewAudioPlayer {
            audioPlayer = selection!.AudioPlayer ()
            audioPlayerHandler = AudioPlayerHandler (musicPlayer: self)
        }
        if (audioPlayer != nil) {
            if getAudioPlayerCurrentTime() == 0 {
                speechSynthesizerHandler.speak (text: "Playing \(selection!.name)")
            }
            
            audioPlayer!.prepareToPlay ()
            audioPlayer!.play ()
        }
        updateIsPlaying ()
    }
    
    func playNext () {
        if selection != nil {
            var selectionIndex = selection!.id
            selectionIndex += 1
            
            let count = musicList.count
            if selectionIndex >= count {
                selectionIndex = 0
            }
            
            pauseSelection ()
            selection = musicList[selectionIndex]
        } else {
            print ("Selection is nil")
        }
    }
    
    private func pauseSelection () {
        if audioPlayer != nil {
            audioPlayer!.pause ()
        }
        updateIsPlaying ()
    }
    
    private func playAt (atTime: Double) {
        if audioPlayer != nil {
            print ("Playing at \(atTime)")
            audioPlayer!.currentTime = atTime
        }
    }
    
    func getAudioPlayerDuration () -> TimeInterval {
        if audioPlayer == nil {
            return 0
        }
        
        return audioPlayer!.duration
    }
    
    func getAudioPlayerCurrentTime () -> TimeInterval {
        if audioPlayer == nil {
            return 0
        }
        
        return audioPlayer!.currentTime
    }
    
    func getSliderValue () -> Float {
        if (audioPlayer == nil) {
            return 0.0
        }
        
        let currentTime = audioPlayer!.currentTime
        let duration = audioPlayer!.duration
        
        let value = Float (currentTime) / Float (duration)
        return value
    }
}

#Preview {
    MusicPlayer()
}
