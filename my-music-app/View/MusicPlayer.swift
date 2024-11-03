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
    @State private var prevPlayingSelection: Playable?

    @State var isPlaying: Bool = false

    @State var sliderValueUser: Float = 0
    @State var sliderValueTimer: Float = 0
    @State var currentTimeString: String = ""
    @State var durationTimeString: String = ""
    @State var sortOrder: PlayableSortOrder = PlayableSortOrder.Ascending

    @State private var musicPlayerObserver: MusicPlayerObserver?
    
    @State private var filterText: String = ""
    @State private var savedFilterText: String = ""
    @State private var organizeBy: String = "Name"
    
    @State private var inSaveDynamicPlaylist = false
    @State private var dynamicPlaylistName: String = ""
    @State private var inEditMode = false
    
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
                    Text ("Playlist: \(playablesManager.basePlaylist.name)")
                        .padding (.leading)
                    Spacer ()
                    if selectedPlaylistCanBeEdited () {
                        Toggle ("", isOn: $inEditMode)
                            .onChange (of: inEditMode) {
                                setEditModeData ()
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
                    if !filterText.isEmpty && !inEditMode && !inSaveDynamicPlaylist {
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
                    if inEditMode && playablesManager.basePlaylistIsDynamic {
                        Button (action: {
                           saveDynamicPlaylistFilterExpression ()
                        }) {
                            Text ("Save")
                        }
                        .padding (.trailing)
                        Button (action: {
                            inEditMode = false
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
                .listStyle (.plain)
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
                Button (action: {   // Play Previous
                    playPrevious ()
                }) {
                    Image (systemName: "backward.circle.fill")
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
                Button (action: {   // Pause or Play Selection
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
                Button (action: {   // Play Next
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
                selection!.removeObserver (observer: musicPlayerObserver!)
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
        prevPlayingSelection = selection
    }
    
    private func playSelection (fromStart: Bool) {
        if isPlaying {
            prevPlayingSelection!.stop ()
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
    
    private func sort () {
        playablesManager.sortWorkingPlayables (sortOrder: sortOrder, organizeBy: getOrganizeByProperty (organizeBy: organizeBy))
    }
    
    private func playNextOrPrevious (playNext: Bool) {
        if selection != nil {
            let playables = playablesManager.getWorkingPlayables ()
            let count = playables.count
            if count <= 0 { return }
            
            var selectionId = selection!.selectionId
            if playNext {
                selectionId += 1
            } else {
                selectionId -= 1
            }
            
            if playNext {
                if selectionId >= count {
                    selectionId = 0
                }
            } else {
                if selectionId < 0 {
                    selectionId = count - 1
                }
            }
            
            // pauseSelection ()
            
            let newSelection = playables[selectionId]
            if newSelection != selection {
                selection!.removeObserver (observer: musicPlayerObserver!)
                selection = playables[selectionId]
            } else {    // Else condition is true when a Playlist has only one Playable
                // In this case, we directly re-play the selection, since the List's
                // OnChange(selection) condition will not be triggered
                playSelection(fromStart: true)
            }
        } else {
            print ("Selection is nil")
        }
    }
    
    func playNext () {
        playNextOrPrevious(playNext: true)
    }

    func playPrevious () {
        playNextOrPrevious(playNext: false)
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
        return !playablesManager.basePlaylist.isReadOnly
        }
    
    private func setEditModeData () {
        playablesManager.setInEditMode (inEditMode: inEditMode)
        if playablesManager.basePlaylistIsDynamic {
            if inEditMode {
                let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist
                savedFilterText = filterText
                filterText = dynamicPlaylist!.filterExpression ?? ""
            } else {
                filterText = savedFilterText
                savedFilterText = ""
            }
        }
    }
    
    private func showInPlaylist (playable: Playable) -> Bool {
        return inEditMode
    }

    private func getInPlaylist (playable: Playable) -> Bool {
        guard let staticPlaylist = playablesManager.basePlaylist as? StaticPlaylist else {
            return false
        }
        return staticPlaylist.hasPlayable (playable: playable)
    }
    
    private func createDynamicPlaylist () {
        do {
            let playlist = try playlistManager.createDynamicPlaylist (
                name: dynamicPlaylistName,
                basePlaylist: playablesManager.basePlaylist,
                filterExpression: filterText)
            dynamicPlaylistName = ""
            inSaveDynamicPlaylist = false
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
    
    private func saveDynamicPlaylistFilterExpression () {
        let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist
        dynamicPlaylist?.setFilterExpression(filterExpression: filterText)
        inEditMode = false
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
