//
//  MusicPlayer.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI
import AVKit
import MediaPlayer
import MyUtilLib

func getOrganizeByProperty (organizeBy: String) -> PlayableProperty? {
    switch organizeBy {
    case "Album":
        return PlayableProperty.Album
    case "Genre":
        return PlayableProperty.Genre
    case "Year":
        return PlayableProperty.Year
    default:
        return nil
    }
}
    
struct MusicPlayer: View {
    let playablesProvider: PlayablesProvider
    
    @State private var selection: Playable?
    
    @State var isPlaying : Bool = false

    @State var sliderValueUser: Float = 0
    @State var sliderValueTimer: Float = 0
    @State var currentTimeString: String = ""
    @State var durationTimeString: String = ""
    @State var sortOrder: SortOrder = SortOrder.Ascending

    @State private var musicPlayerObserver: MusicPlayerObserver?
    
    @State private var filterText: String = ""
    @State var organizeBy: String = "Genre"
    
    init (playablesProvider: PlayablesProvider) {
        self.playablesProvider = playablesProvider
        playablesProvider.filterText = filterText
        playablesProvider.sortCurrentPlayables (sortOrder: sortOrder, organizeBy: getOrganizeByProperty (organizeBy: organizeBy))
    }
    
    var body: some View {

            NavigationStack {
                VStack {
                    HStack {
                        Spacer ()
                        Text ("Organize By")
                        Picker(selection: $organizeBy, label: Text("Organize By")) {
                            Text("Song").tag("Song")
                            Text("Album").tag("Album")
                            Text("Genre").tag("Genre")
                            Text("Year").tag("Year")
                        }
                        Spacer ()
                    }
                    
                    List (playablesProvider.currentPlayables, id:\.self, selection: $selection) { playable in
                        PlayableRow (playable: playable, organizeBy: organizeBy)
                    }
                    .searchable (text: $filterText)
                    .onChange (of: filterText) {
                        playablesProvider.filterText = filterText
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
                    .onChange (of: organizeBy) {
                        print ("Change organizeBy \(organizeBy)")
                        sort ()
                    }
                }

                HStack {
                    Spacer ()
                    Button (action: {
                        sortOrder = sortOrder.getNext ()
                        sort ()
                    }) {
                        Image (systemName: sortOrder.getDisplayImageName ())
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
            let speechSynthesizerHandler = SpeechSynthesizerHandler ()
            speechSynthesizerHandler.speakInIndianEnglish (text: "Now Playing \(selection.name)")
        }

        selection.play ()
        updateIsPlaying ()
    }
    
    func sort () {
        playablesProvider.sortCurrentPlayables (sortOrder: sortOrder, organizeBy: getOrganizeByProperty (organizeBy: organizeBy))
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

/*
func setupNotificationView () {
    var nowPlayingInfo = [String(), String()]
    nowPlayingInfo[MPMediaItemPropertyTitle] = "song name"
    nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = "album name"
    nowPlayingInfo[MPMediaItemPropertyArtist] = "artist name"
    nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = currentSongDuration
    self.nowPlayingInfo?[MPMediaItemPropertyArtwork] = MPMediaItemArtwork (boundsSize: img.size, requestHandler: { (size) -> UIImage in return img
    })
    
    
    MPNowPlayingInfoCenter.default().nowPlayingInfo
}
 */

#Preview {
    let playableSource = PlayableSource.playableSources![0]
    return MusicPlayer (playablesProvider: PlayablesProvider (masterPlayables: playableSource.playables!))
}
