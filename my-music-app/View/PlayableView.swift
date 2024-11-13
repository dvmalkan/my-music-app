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
import ArgumentParser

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
    
struct PlayableView: View {
    var playlistManager: PlaylistManager
    @ObservedObject var playablesManager: PlayablesManager

    @State private var selection: Playable?
    @State private var prevPlayingSelection: Playable?

    @State var isPlaying: Bool = false

    @State var sortOrder: PlayableSortOrder = PlayableSortOrder.Ascending

    @State private var playableViewObserver: PlayableViewObserver?
    
    @State private var filterText: String = ""
    @State private var savedFilterText: String = ""
    @State private var organizeBy: String = "Name"
    
    @State private var creatingDynamicPlaylist = false
    @FocusState private var newDynamicPlaylistTextfieldFocused: Bool
    @State private var dynamicPlaylistName: String = ""
    @State private var inEditMode = false
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    private let buttonIconSize = 30.0

    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager

        playablesManager.sortWorkingPlayables (sortOrder: sortOrder, organizeBy: getOrganizeByProperty (organizeBy: organizeBy))
    }
    
    var body: some View {
        // let _ = Self._printChanges ()
            VStack {
                HStack {
                    getImage (playlist: playablesManager.basePlaylist)
                        .resizable()
                        .frame (width: 30, height: 30)
                        .padding(.leading)
                    Text (getPlaylistPath ())
                        .foregroundColor (.primary)
                        .font (.body)
                    Spacer ()
                    if selectedPlaylistCanBeEdited () { // Decide whether to show the Edit toggle button or not.
                        Toggle ("Edit", isOn: $inEditMode)
                            .padding(.trailing)
                            .toggleStyle (.button)
                            .onChange (of: inEditMode) {
                                setEditModeData ()
                            }
                    }
                } // HStack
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
                    if !filterText.isEmpty && !inEditMode && !creatingDynamicPlaylist {
                        Button (action: {
                            creatingDynamicPlaylist = true
                            newDynamicPlaylistTextfieldFocused = true
                        }) {
                            DynamicPlaylist.getImage ()
                                .resizable()
                                .frame (width: buttonIconSize, height: buttonIconSize)
                        }
                        .padding (.trailing)
                    }
                } // HStack
                
                HStack {
                    if creatingDynamicPlaylist {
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
                            .focused ($newDynamicPlaylistTextfieldFocused)
                        Button (action: {
                            createDynamicPlaylist ()
                        }) {
                            Text ("Create")
                        }
                        .padding (.trailing)
                        Button (action: {
                            creatingDynamicPlaylist = false
                            newDynamicPlaylistTextfieldFocused = false
                        }) {
                            Text ("Cancel")
                        }
                        .padding (.trailing)
                    }
                    if inEditMode && playablesManager.basePlaylistIsDynamic () {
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
                } // HStack

                ScrollViewReader { scrollviewReader in
                    List (playablesManager.getWorkingPlayables (filterText: filterText), id:\.self, selection: $selection) { playable in
                        PlayableRow (
                            playablesManager: playablesManager,
                            playable: playable,
                            organizeBy: organizeBy,
                            showInPlaylist: showInPlaylist (playable: playable),
                            inPlaylist: getInPlaylist (playable: playable))
                        .id (playable.selectionId)
                    } // List
                    .listStyle (.plain)
                    .onChange (of: selection) {
                        if selection != nil {
                            if playableViewObserver == nil {
                                playableViewObserver = PlayableViewObserver (playableView: self)
                            }
                            playSelection (fromStart: true)
                            selection!.addObserver (observer: playableViewObserver!)
                            let filterMessage = selection!.filterMessage ?? ""
                            debugPrint ("Filter Message = \(filterMessage)")
                            if !selection!.isVisible {
                                scrollviewReader.scrollTo (selection?.selectionId, anchor: .center)
                            }
                        }
                    }
                    .onChange (of: organizeBy) {
                        sort ()
                        scrollviewReader.scrollTo (selection?.selectionId, anchor: .center)
                    }
                    .onChange (of: sortOrder) {
                        scrollviewReader.scrollTo (selection?.selectionId, anchor: .center)
                    }
                } // ScrollViewReader

            HStack {
                Picker (selection: $organizeBy, label: Text("Organize By")) {
                    Text("Name").tag("Name")
                    Text("Album").tag("Album")
                    Text("Genre").tag("Genre")
                    Text("Year").tag("Year")
                }
                Button (action: {   // Sort Button
                    sortOrder = sortOrder.getNext ()
                    sort ()
                }) {
                    Image (systemName: sortOrder.getDisplayImageName ())
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
                Spacer ()
                Button (action: {   // Play Previous Button
                }) {
                    Image (systemName: "backward.circle.fill")
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
                .simultaneousGesture (
                    SimultaneousGesture (TapGesture(count: 1),TapGesture(count: 2)).onEnded {
                        gestures in
                        if gestures.second != nil {
                            playPreviousGroup ()
                        } else if gestures.first != nil {
                            playPrevious ()
                        }
                    })
                Button (action: {   // Pause or Play Selection Button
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
                Button (action: {   // Play Next Button
                }) {
                    Image (systemName: "forward.circle.fill")
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
                .simultaneousGesture (
                    SimultaneousGesture (TapGesture(count: 1),TapGesture(count: 2)).onEnded {
                        gestures in
                        if gestures.second != nil {
                            playNextGroup ()
                        } else if gestures.first != nil {
                            playNext ()
                        }
                    })
                Spacer ()
            } // HStack
            
            if isPlaying {
                PlayableProgressBar (selection: $selection, isPlaying: $isPlaying)
            }
            else {
                HStack {
                    Text ("\(playablesManager.getWorkingPlayables().count) songs, Time = \(getTotalDuration ())")
                        .padding ()
                    Spacer ()
                } // HStack
            }
        }
        .onDisappear {
            if selection != nil {
                selection!.removeObserver (observer: playableViewObserver!)
                selection!.stop ()
            }
            selection = nil
        }
    } // Body View
    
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
    
    private func setAndPlay (newSelection: Playable) {
        if newSelection != selection {
            // pauseSelection ()
            selection!.removeObserver (observer: playableViewObserver!)
            
            // We just change 'selection' to 'newSelection' here. The change in 'selection' is
            // picked up by the List's OnChange(selection) event, which then plays the 'newSelection'
            selection = newSelection
        } else {    // Else condition is true when a Playlist has only one Playable
            // In this case, we directly re-play the selection, since the List's
            // OnChange(selection) condition will not be triggered.
            playSelection (fromStart: true)
        }
    }
    
    // Returns the next (or previous) Id in 'Int'. The 'Bool' value represents
    // if recircling back to the top (or bottom)
    private func getNextOrPreviousId (currentId: Int, count: Int, playNext: Bool) -> (Int, Bool) {
        var newId = playNext ? currentId + 1 : currentId - 1
        
        var recircle = false
        if playNext {
            if newId >= count {
                newId = 0
                recircle = true
            }
        } else {
            if newId < 0 {
                newId = count - 1
                recircle = true
            }
        }
        
        return (newId, recircle)
    }
    
    private func playNextOrPrevious (playNext: Bool) {
        if selection == nil {
            debugPrint ("Selection is nil")
            return
        }
        
        let playables = playablesManager.getWorkingPlayables ()
        let count = playables.count
        if count <= 0 { return }
        
        let (newId, _) = getNextOrPreviousId (currentId: selection!.selectionId, count: count, playNext: playNext)
        setAndPlay (newSelection: playables[newId])
    }
    
    func playNext () {
        playNextOrPrevious (playNext: true)
    }

    func playPrevious () {
        playNextOrPrevious (playNext: false)
    }
    
    // Returns the next (or previous) Group Id in 'Int'. The 'Bool' value represents if
    // recircling back to the top (or bottom).
    private func getNextOrPreviousGroupId (currentId: Int, playables: [Playable], organizeBy: String?, playNext: Bool) -> (Int, Bool) {
        guard let organizeBy = organizeBy else {
            return getNextOrPreviousId (currentId: currentId, count: playables.count, playNext: playNext)
        }
        
        let property = getOrganizeByProperty (organizeBy: organizeBy)
        let currentPropValue = playables[currentId].playableItem.getProperty (property: property!)

        var newId = currentId
        var recircle = false
        while true {
            (newId, recircle) = getNextOrPreviousId (currentId: newId, count: playables.count, playNext: playNext)
            if recircle { return (newId, recircle) }
            
            let newPropValue = playables[newId].playableItem.getProperty (property: property!)
            
            if currentPropValue == nil && newPropValue == nil { continue }
            if currentPropValue == nil || newPropValue == nil { break }
            
            let compare = currentPropValue!.localizedCaseInsensitiveCompare (newPropValue!)
            if compare == ComparisonResult.orderedSame { continue }
            
            break
        }
        return (newId, false)
    }
    
    private func getTopGroupId (currentId: Int, playables: [Playable], organizeBy: String?) -> Int {
        guard let organizeBy = organizeBy else {
            return currentId
        }
        
        let property = getOrganizeByProperty (organizeBy: organizeBy)
        let currentPropValue = playables[currentId].playableItem.getProperty (property: property!)

        var prevId = currentId
        var newId = currentId
        var recircle = false
        while true {
            (newId, recircle) = getNextOrPreviousId (currentId: prevId, count: playables.count, playNext: false)
            if recircle { return prevId }
            
            let newPropValue = playables[newId].playableItem.getProperty (property: property!)
            
            if currentPropValue == nil && newPropValue == nil {
                prevId = newId
                continue
            }
            if currentPropValue == nil || newPropValue == nil { break }
            
            let compare = currentPropValue!.localizedCaseInsensitiveCompare (newPropValue!)
            if compare == ComparisonResult.orderedSame {
                prevId = newId
                continue
            }
            
            break
        }
        return prevId
    }

    private func playNextOrPreviousGroup (playNext: Bool) {
        if selection == nil {
            debugPrint ("Selection is nil")
            return
        }
        
        let playables = playablesManager.getWorkingPlayables ()
        let count = playables.count
        if count <= 0 { return }
        
        let (newId, _) = getNextOrPreviousGroupId (currentId: selection!.selectionId, playables: playables, organizeBy: organizeBy, playNext: playNext)
        if playNext {
            setAndPlay (newSelection: playables[newId])
            return
        }
        
        // If !playNext, we need to traverse to the top of the group
        let topId = getTopGroupId (currentId: newId, playables: playables, organizeBy: organizeBy)
        setAndPlay (newSelection: playables[topId])
    }
    
    func playNextGroup () {
        playNextOrPreviousGroup (playNext: true)
    }
    
    func playPreviousGroup () {
        playNextOrPreviousGroup (playNext: false)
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
    
    func getCurrentTime () -> TimeInterval {
        if selection != nil {
            return selection!.getCurrentTime ()
        }
        return 0
    }
     private func getTotalDuration () -> String {
         var duration: TimeInterval = 0
         
         for playable in playablesManager.getWorkingPlayables () {
             duration = duration + playable.getDuration ()
         }
         let formatter = DateComponentsFormatter ()
         let durationString = formatter.string (from: duration)
         return durationString!
    }
    
   
    private func selectedPlaylistCanBeEdited () -> Bool {
        if creatingDynamicPlaylist { return false }
        return !playablesManager.basePlaylist.isReadOnly
        }
    
    private func setEditModeData () {
        playablesManager.setInEditMode (inEditMode: inEditMode)
        if playablesManager.basePlaylistIsDynamic () {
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
        let staticPlaylist = playablesManager.basePlaylist as? StaticPlaylist
        return inEditMode && staticPlaylist != nil
    }

    private func getInPlaylist (playable: Playable) -> Bool {
        guard let staticPlaylist = playablesManager.basePlaylist as? StaticPlaylist else {
            return false
        }
        return staticPlaylist.hasPlayable (playable: playable)
    }
    
    private func createDynamicPlaylist () {
        do {
            try playlistManager.createDynamicPlaylist (
                name: dynamicPlaylistName,
                basePlaylist: playablesManager.basePlaylist,
                filterExpression: filterText)
            dynamicPlaylistName = ""
            creatingDynamicPlaylist = false
            newDynamicPlaylistTextfieldFocused = false
        } catch {
            switch error {
            case let ErrorPlaylistCreate.AlreadyExists(value):
                alertMessage = value
                showAlert = true
            default:
                debugPrint ("Unknown error")
            }
        }
    }
    
    private func saveDynamicPlaylistFilterExpression () {
        let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist
        dynamicPlaylist?.setFilterExpression (filterExpression: filterText)
        inEditMode = false
    }
    
    private func getPlaylistPath () -> String {
        let playlist = playablesManager.basePlaylist
        let playlistName = playlist.name
        
        guard let dynamicPlaylist = playlist as? DynamicPlaylist else {
            return playlistName
        }
        guard let parentPlaylist = dynamicPlaylist.basePlaylist else {
            return playlistName
        }
        let parentPlaylistName = parentPlaylist.name
        return "\(playlistName)->\(parentPlaylistName)"
    }
}

private class PlayableViewObserver: PlayableObserver {
    var playableView: PlayableView
    
    init (playableView: PlayableView) {
        self.playableView = playableView
    }
    
    func playableFinishedPlaying () {
        playableView.playNext ()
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
    let playlistManager = PlaylistManager (allPlaylist: allPlaylist, loadMetadataTask: loadMetadataAsTask)
    let playablesManager = PlayablesManager (allPlaylist: allPlaylist, basePlaylist: allPlaylist)
    PlayableView (playlistManager: playlistManager, playablesManager: playablesManager)
}
