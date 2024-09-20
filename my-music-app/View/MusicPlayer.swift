//
//  MusicPlayer.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI
import AVKit

struct MusicPlayer: View {
    let playablesProvider: PlayablesProvider
    
    @State private var selection: Playable?
    
    @State var isPlaying : Bool = false

    @State var sliderValueUser: Float = 0
    @State var sliderValueTimer: Float = 0
    @State var currentTimeString: String = ""
    @State var durationTimeString: String = ""
    @State var refresh: Bool = false

    private let speechSynthesizerHandler = SpeechSynthesizerHandler ()
    @State private var musicPlayerObserver: MusicPlayerObserver?
    
    @State private var searchText: String = ""

    init (playablesProvider: PlayablesProvider) {
        self.playablesProvider = playablesProvider
        playablesProvider.filterText = searchText
        
        print ("Count = \(playablesProvider.currentPlayables.count)")
    }
    
    var body: some View {

            NavigationStack {
                VStack {
                    Text ("Songs: \(searchText)")
                        .font (.title)
                    
                    List (playablesProvider.currentPlayables, id:\.self, selection: $selection) { playable in
                        PlayableRow (playable: playable)
                    }
                    .searchable (text: $searchText)
                    .onChange (of: searchText) {
                        print ("Search text changed")
                        playablesProvider.filterText = searchText
                    }
                    .onChange (of: selection) {
                        print ("OnChange")
                        if selection != nil {
                            if musicPlayerObserver == nil {
                                musicPlayerObserver = MusicPlayerObserver (musicPlayer: self)
                            }
                        playSelection (fromStart: true)
                        selection!.addObserver (observer: musicPlayerObserver!)
                        selection!.playableItem.printMetadata ()
                        }
                    }
                }

                HStack {
                    Spacer ()
                    Button (action: {
                        shuffle ()
                        refresh.toggle ()
                    }) {
                        Image (systemName: "shuffle.circle.fill")
                            .resizable ()
                            .frame (width: 50, height: 50)
                    }
                    Spacer ()
                    Button (action: {
                        if isPlaying {
                            pauseSelection ()
                        } else {
                            playSelection (fromStart: false)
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
    
    private func playSelection (fromStart: Bool) {
        if isPlaying {
            selection!.stop ()
        }
        
        let playables = playablesProvider.currentPlayables
        if selection == nil && playables.count > 0 {
            selection = playables[0]
        }
        
        guard let selection = selection else {
            return
        }
            
        if fromStart {
            selection.playAt (atTime: 0.0)
        }
            
        if getCurrentTime () == 0 {
            speechSynthesizerHandler.speakInIndianEnglish (text: "Now Playing ")
            speechSynthesizerHandler.speakInHindi (text: "\(selection.name)")
        }

        selection.play ()
        updateIsPlaying ()
    }
    
    func shuffle () {
        playablesProvider.shuffleCurrentPlayables ()
    }
    
    func playNext () {
        if selection != nil {
            var selectionId = selection!.selectionId
            selectionId += 1
            
            let playables = playablesProvider.currentPlayables
            let count = playables.count
            if selectionId >= count {
                selectionId = 0
            }
            
            pauseSelection ()
            selection = playables[selectionId]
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
        musicPlayer.playNext ()
    }

}


#Preview {
    let playableSource = PlayableSource.playableSources![0]
    return MusicPlayer (playablesProvider: PlayablesProvider (masterPlayables: playableSource.playables!))
}

