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
import Playlist

func getOrganizeByProperty (organizeBy: String) -> PlayableProperty? {
    switch organizeBy {
    case "Album":
        return PlayableProperty.Album
    case "Genre":
        return PlayableProperty.Genre
    case "Year":
        return PlayableProperty.Year
    case "Name":
        return PlayableProperty.Name
    case "Title":
        return PlayableProperty.Title
    default:
        return PlayableProperty.Artist
    }
}
    
struct MusicPlayer: View {
    @ObservedObject var playablesManager: PlayablesManager
    var playlistManager: PlaylistManager

    @State private var selection: Playable?
    @State private var previousSelection: Playable?

    @State var isPlaying: Bool = false

    @State var sliderValueUser: Float = 0
    @State var sliderValueTimer: Float = 0
    @State var currentTimeString: String = ""
    @State var durationTimeString: String = ""
    @State var sortOrder: PlayableSortOrder = PlayableSortOrder.Ascending

    @State private var musicPlayerObserver: MusicPlayerObserver?
    
    @State private var filterText: String = ""
    @State private var organizeBy: String = "Name"
    
    @State private var inSaveDynamicPlaylist = false
    @State private var dynamicPlaylistName: String = ""
    @State private var inEditSelectedStaticPlaylist = false
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    private let buttonIconSize = 30.0
    
    init (playablesManager: PlayablesManager, playlistManager: PlaylistManager) {
        self.playablesManager = playablesManager
        self.playlistManager = playlistManager
        
        playablesManager.sortWorkingPlayables (sortOrder: sortOrder, organizeBy: getOrganizeByProperty (organizeBy: organizeBy))
    }
    
    var body: some View {

            VStack {
                HStack {
                    Text ("Selected Playlist: \(playablesManager.basePlaylist.name)")
                        .padding (.leading)
                    Spacer ()
                    if selectedPlaylistCanBeEdited () {
                        Toggle ("", isOn: $inEditSelectedStaticPlaylist)
                            .onChange (of: inEditSelectedStaticPlaylist) {
                                playablesManager.setInEditMode (inEditMode: inEditSelectedStaticPlaylist)
                            }
                    }
                    Spacer ()
                }
                HStack {
                    Spacer ()
                    TextField ("", text:$filterText, prompt: Text("Find"))
                        .padding ()
                        .textInputAutocapitalization (.never)
                        .disableAutocorrection (true)
                        .overlay(
                                RoundedRectangle (cornerRadius: 10)
                                    .stroke (Color.cyan, lineWidth: 2)
                            )
                        .alert (alertMessage, isPresented: $showAlert) {
                            Button ("OK", role: .cancel) { }
                        }
                    Spacer ()
                    if !filterText.isEmpty && !inEditSelectedStaticPlaylist && !inSaveDynamicPlaylist {
                        Button (action: {
                            inSaveDynamicPlaylist = true
                        }) {
                            DynamicPlaylist.getImage ()
                                .resizable()
                                .frame (width: buttonIconSize, height: buttonIconSize)
                        }
                        .padding (.trailing)
                    }
                }
                
                HStack {
                    if inSaveDynamicPlaylist {
                        Spacer ()
                        TextField ("", text:$dynamicPlaylistName, prompt: Text("New playlist name"))
                            .padding ()
                            .textInputAutocapitalization (.never)
                            .disableAutocorrection (true)
                            .overlay(
                                    RoundedRectangle (cornerRadius: 10)
                                        .stroke (Color.cyan, lineWidth: 2)
                                )
                            .onSubmit {
                                createDynamicPlaylist ()

                            }
                        Button (action: {
                            createDynamicPlaylist ()
                        }) {
                            Text ("Save")
                        }
                        .padding (.trailing)
                        Button (action: {
                            inSaveDynamicPlaylist = false
                        }) {
                            Text ("Cancel")
                        }
                        .padding (.trailing)
                    }
                }

                List (playablesManager.getWorkingPlayables (filterText: filterText), id:\.self, selection: $selection) { playable in
                    PlayableRow (
                        playablesManager: playablesManager,
                        playable: playable,
                        organizeBy: organizeBy,
                        showInPlaylist: showInPlaylist (playable: playable),
                        inPlaylist: getInPlaylist (playable: playable))
                }
                .onChange (of: selection) {
                    if selection != nil {
                        if musicPlayerObserver == nil {
                            musicPlayerObserver = MusicPlayerObserver (musicPlayer: self)
                        }
                        playSelection (fromStart: true)
                        selection!.addObserver (observer: musicPlayerObserver!)
                        let filterMessage = selection!.filterMessage ?? ""
                        print ("Filter Message = \(filterMessage)")
                    }
                }
                .onChange (of: organizeBy) {
                    sort ()
                }

            HStack {
                Picker (selection: $organizeBy, label: Text("Organize By")) {
                    Text("Name").tag("Name")
                    Text("Title").tag("Title")
                    Text("Album").tag("Album")
                    Text("Genre").tag("Genre")
                    Text("Year").tag("Year")
                }
                Button (action: {
                    sortOrder = sortOrder.getNext ()
                    sort ()
                }) {
                    Image (systemName: sortOrder.getDisplayImageName ())
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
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
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
                Button (action: {
                    playNext ()
                }) {
                    Image (systemName: "forward.circle.fill")
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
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
        previousSelection = selection
    }
    
    private func playSelection (fromStart: Bool) {
        if isPlaying {
            previousSelection!.stop ()
        }
        
        let playables = playablesManager.getWorkingPlayables ()
        if selection == nil && playables.count > 0 {
            selection = playables[0]
        }
        
        guard let selection = selection else { return }
            
        if fromStart {
            selection.playAt (atTime: 0.0)
        }
            
        /*
        if getCurrentTime () == 0 {
            let speechSynthesizerHandler = SpeechSynthesizerHandler ()
            speechSynthesizerHandler.speakInIndianEnglish (text: "Now Playing \(selection.name)")
        }
         */

        selection.play ()
        updateIsPlaying ()
    }
    
    func sort () {
        playablesManager.sortWorkingPlayables (sortOrder: sortOrder, organizeBy: getOrganizeByProperty (organizeBy: organizeBy))
    }
    
    func playNext () {
        if selection != nil {
            var selectionId = selection!.selectionId
            selectionId += 1
            
            let playables = playablesManager.getWorkingPlayables ()
            let count = playables.count
            if count <= 0 { return }
            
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
    
    private func selectedPlaylistCanBeEdited () -> Bool {
        if inSaveDynamicPlaylist { return false }
        guard let selectedPlaylist = playablesManager.basePlaylist as? StaticPlaylist else { return false }
        return !selectedPlaylist.isReadOnly
        }
    
    private func showInPlaylist (playable: Playable) -> Bool {
        return inEditSelectedStaticPlaylist
    }

    private func getInPlaylist (playable: Playable) -> Bool {
        guard let staticPlaylist = playablesManager.basePlaylist as? StaticPlaylist else {
            return false
        }
        return staticPlaylist.hasPlayable (playable: playable)
    }
    
    private func createDynamicPlaylist () {
        let playlist = DynamicPlaylist (
            name: dynamicPlaylistName,
            basePlaylist: playablesManager.basePlaylist,
            filterExpression: filterText)
        
        do {
            try playlistManager.addPlaylist (playlist: playlist)
            dynamicPlaylistName = ""
            inSaveDynamicPlaylist = false

            print ("Dynamic Playlist: \(playlist.name) created")
        } catch {
            switch error {
            case let ErrorPlaylistCreate.AlreadyExists(value):
                alertMessage = value
                showAlert = true
            default:
                print ("Unknown error")
            }
        }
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
    nowPlayingInfo[MPMediaItemPropertyTitle] = "title name"
    nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = "album name"
    nowPlayingInfo[MPMediaItemPropertyArtist] = "artist name"
    nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = currentSongDuration
    self.nowPlayingInfo?[MPMediaItemPropertyArtwork] = MPMediaItemArtwork (boundsSize: img.size, requestHandler: { (size) -> UIImage in return img
    })
    
    
    MPNowPlayingInfoCenter.default().nowPlayingInfo
}
 */

#Preview {
    let allPlaylist = getAllPlaylist ()
    let playlistManager = PlaylistManager (allPlaylist: allPlaylist)
    let playablesManager = PlayablesManager (allPlaylist: allPlaylist, basePlaylist: allPlaylist)
    MusicPlayer (playablesManager: playablesManager, playlistManager: playlistManager)
}
