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

struct PlayablesView: View {
    @Binding var switchToPlaylistView: Bool
    var playlistManager: PlaylistManager
    @ObservedObject var playablesManager: PlayablesManager
    var settings: PlaylistSettings
    let nowPlayableCommandHandler: NowPlayableCommandHandler?
    
    @ObservedObject private var groupByModel: GroupByModel
    @State private var currentGroupByString: String

    @State private var selection: Playable?
    @State private var prevPlayingSelection: Playable?

    @State var isPlaying: Bool = false

    @State var sortOrder: PlayableSortOrder = PlayableSortOrder.Ascending

    @State private var playableViewObserver: PlayableViewObserver?
    
    @State private var filterText: String = ""
    @State private var savedFilterText: String = ""

    @State private var creatingDynamicPlaylist = false
    @FocusState private var newDynamicPlaylistTextfieldFocused: Bool
    @State private var dynamicPlaylistName: String = ""
    @State private var inEditMode = false
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    @State private var firstTime = true
    private let buttonIconSize = 30.0

    // Check link to understand how @Binding needs to be setup without compilation error.
    // https://stackoverflow.com/questions/56973959/swiftui-how-to-implement-a-custom-init-with-binding-variables
    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager, settings: PlaylistSettings, switchToPlaylistView: Binding<Bool>, nowPlayableCommandHandler: NowPlayableCommandHandler? = nil) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
        self.settings = settings
        
        self._switchToPlaylistView = switchToPlaylistView
        self.nowPlayableCommandHandler = nowPlayableCommandHandler


        self.groupByModel = settings.groupByModel
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue
        
        playablesManager.sortWorkingPlayables (sortOrder: sortOrder, groupBy: groupByModel.currentGroupBy)
        if self.nowPlayableCommandHandler != nil {
            self.nowPlayableCommandHandler!.playablesView = self
        }
    }
    
    
    var body: some View {
        // let _ = Self._printChanges ()
        VStack {
            HStack {
                Button (action: { // Playlist
                    self.switchToPlaylistView = true
                }) {
                    getImage (playlist: playablesManager.basePlaylist)
                        .resizable()
                        .frame (width: 30, height: 30)
                        .padding(.leading)
                    Text (getPlaylistPath (playlist: playablesManager.basePlaylist))
                        .foregroundColor (.primary)
                        .font (.body)
                }
                .padding (.leading)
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
                    Button (action: { // Create Dynamic Playlist
                        creatingDynamicPlaylist = true
                        newDynamicPlaylistTextfieldFocused = true
                    }) {
                        DynamicPlaylist.getImage ()
                            .resizable()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .padding (.trailing)
                }
                if inEditMode && playablesManager.basePlaylistIsDynamic () {
                    Button (action: {   // Save
                        saveDynamicPlaylistFilterExpression ()
                    }) {
                        Image (systemName: "square.and.arrow.down")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .padding (.trailing)
                    .disabled (isDynamicPlaylistEdited ())
                    Button (action: {
                        revertDynamicPlaylistFilterExpression ()
                    }) { // Revert
                        Image (systemName: "arrow.uturn.backward")
                            .resizable ()
                            .frame (width: buttonIconSize - 10, height: buttonIconSize - 10)
                    }
                    .padding (.trailing)
                    .disabled (isDynamicPlaylistEdited ())
                    Button (action: {
                        inEditMode = false
                    }) { // Cancel
                        Image (systemName: "xmark")
                            .resizable ()
                            .frame (width: buttonIconSize - 10, height: buttonIconSize - 10)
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
                    Button (action: {   // Create/Save
                        createDynamicPlaylist ()
                    }) {
                        Image (systemName: "square.and.arrow.down")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .padding (.trailing)
                    Button (action: {   // Cancel
                        creatingDynamicPlaylist = false
                        newDynamicPlaylistTextfieldFocused = false
                    }) {
                        Image (systemName: "xmark")
                            .resizable ()
                            .frame (width: buttonIconSize - 10, height: buttonIconSize - 10)
                    }
                    .padding (.trailing)
                }   // end of "if creatingDynamicPlaylist"
            } // HStack
            
            ScrollViewReader { scrollviewReader in
                List (playablesManager.getWorkingPlayables (filterText: filterText), id:\.self, selection: $selection) { playable in
                    PlayableRow (
                        playablesManager: playablesManager,
                        playable: playable,
                        groupBy: groupByModel.currentGroupBy,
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
                .onChange (of: groupByModel) {
                    sort ()
                    scrollviewReader.scrollTo (selection?.selectionId, anchor: .center)
                }
                .onChange (of: sortOrder) {
                    scrollviewReader.scrollTo (selection?.selectionId, anchor: .center)
                }
                .onAppear () {
                    self.settings.set (lastPlaylist: playablesManager.basePlaylist)
                    if firstTime && playablesManager.startPlayable != nil {
                        setAndPlay (newSelection: playablesManager.startPlayable!)
                        firstTime.toggle ()
                    }
                    
                }
            } // ScrollViewReader
            
            HStack {
                GroupByPicker (groupByModel: groupByModel, currentGroupByString: $currentGroupByString)
                    .onChange (of: currentGroupByString) {
                        groupByModel.setCurrentFrom (rawValue: currentGroupByString)
                        groupByModel.broadcastChange ()
                        sort ()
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
            PlayableProgressBar (selection: $selection, isPlaying: $isPlaying)
            HStack {
                if selection != nil {
                    Text ("\(selection!.name)")
                        .padding (.leading)
                } else {
                    Text ("\(playablesManager.getWorkingPlayables ().count) songs, Time = \(getTotalDuration ())")
                        .padding (.leading)
                }
                Spacer ()
            }
        } // VStack
        /*
        .onDisappear {
            if selection != nil {
                selection!.removeObserver (observer: playableViewObserver!)
                selection!.stop ()
            }
            selection = nil
        }
         */
    } // Body View
    
    private func updateIsPlaying () {
        isPlaying = selection != nil && selection!.isPlaying ()
        prevPlayingSelection = selection
    }
    
    func playSelection (fromStart: Bool) {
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
        setupNotificationView ()
    }
    
    private func sort () {
        playablesManager.sortWorkingPlayables (sortOrder: sortOrder, groupBy: groupByModel.currentGroupBy, propagateChange: true)
    }
    
    private func setAndPlay (newSelection: Playable) {
        if newSelection != selection {
            if nil != selection {
                selection!.removeObserver (observer: playableViewObserver!)
            }
            
            // We just change 'selection' to 'newSelection' here. The change in 'selection' is
            // picked up by the List's OnChange(selection) event, which then plays the 'newSelection'
            selection = newSelection
            self.settings.set (lastPlayable: selection)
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
    private func getNextOrPreviousGroupId (currentId: Int, playables: [Playable], groupBy: GroupBy, playNext: Bool) -> (Int, Bool) {
        
        let property = groupBy.getPlayableProperty ()
        let currentPropValue = playables[currentId].playableItem.getProperty (property: property)

        var newId = currentId
        var recircle = false
        while true {
            (newId, recircle) = getNextOrPreviousId (currentId: newId, count: playables.count, playNext: playNext)
            if recircle { return (newId, recircle) }
            
            let newPropValue = playables[newId].playableItem.getProperty (property: property)
            
            if currentPropValue == nil && newPropValue == nil { continue }
            if currentPropValue == nil || newPropValue == nil { break }
            
            let compare = currentPropValue!.localizedCaseInsensitiveCompare (newPropValue!)
            if compare == ComparisonResult.orderedSame { continue }
            
            break
        }
        return (newId, false)
    }
    
    private func getTopGroupId (currentId: Int, playables: [Playable], groupBy: GroupBy) -> Int {
        
        let property = groupBy.getPlayableProperty ()
        let currentPropValue = playables[currentId].playableItem.getProperty (property: property)

        var prevId = currentId
        var newId = currentId
        var recircle = false
        while true {
            (newId, recircle) = getNextOrPreviousId (currentId: prevId, count: playables.count, playNext: false)
            if recircle { return prevId }
            
            let newPropValue = playables[newId].playableItem.getProperty (property: property)
            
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
        
        let (newId, _) = getNextOrPreviousGroupId (currentId: selection!.selectionId, playables: playables, groupBy: groupByModel.currentGroupBy, playNext: playNext)
        if playNext {
            setAndPlay (newSelection: playables[newId])
            return
        }
        
        // If !playNext, we need to traverse to the top of the group
        let topId = getTopGroupId (currentId: newId, playables: playables, groupBy: groupByModel.currentGroupBy)
        setAndPlay (newSelection: playables[topId])
    }
    
    func playNextGroup () {
        playNextOrPreviousGroup (playNext: true)
    }
    
    func playPreviousGroup () {
        playNextOrPreviousGroup (playNext: false)
    }
    
    func pauseSelection () {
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
            alertMessage = "Playlist \(dynamicPlaylistName) created"
            showAlert = true
            
            dynamicPlaylistName = ""
            creatingDynamicPlaylist = false
            newDynamicPlaylistTextfieldFocused = false
            filterText = ""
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
        guard let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist else {
            return
        }
        dynamicPlaylist.setFilterExpression (filterExpression: filterText)
        inEditMode = false
    }
    
    private func isDynamicPlaylistEdited () -> Bool {
        guard let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist else {
            return false
        }
        return dynamicPlaylist.filterExpression == filterText
    }
    
    private func revertDynamicPlaylistFilterExpression () {
        guard let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist else {
            return
        }
        return filterText = dynamicPlaylist.filterExpression ?? ""
    }
    
    /*
    func setupMediaPlayerNoticationView () {
        let commandCenter = MPRemoteCommandCenter.shared ()
        
        // Add handler for Play Command
        commandCenter.playCommand.addTarget {_ in
            self.playSelection (fromStart: false)
            return .success
        }
        // Add handler for Pause Command
        commandCenter.pauseCommand.addTarget {_ in
            self.pauseSelection ()
            return .success
        }
        commandCenter.previousTrackCommand.addTarget {_ in
            self.playPrevious ()
            return .success
        }
        commandCenter.nextTrackCommand.addTarget {_ in
            self.playNext ()
            return .success
        }
    }
     */
    
    func setupNotificationView () {
        var nowPlayingInfo = [String : Any]()
        nowPlayingInfo[MPMediaItemPropertyTitle] = self.selection!.name
        nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = self.selection!.playableItem.getProperty (property: .Album)
        /*
         nowPlayingInfo[MPMediaItemPropertyArtist] = "artist name"
        nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = currentSongDuration
        self.nowPlayingInfo?[MPMediaItemPropertyArtwork] = MPMediaItemArtwork (boundsSize: img.size, requestHandler: { (size) -> UIImage in
            return img
        })
         */
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }


} // PlayableView

private class PlayableViewObserver: PlayableObserver {
    var playableView: PlayablesView
    
    init (playableView: PlayablesView) {
        self.playableView = playableView
    }
    
    func playableFinishedPlaying () {
        playableView.playNext ()
    }

}


#Preview {
    @Previewable @State var switchToPlaylistView = false
    let settings = PlaylistSettings ()
    let allPlaylist = getAllPlaylist ()
    let playlistManager = PlaylistManager (allPlaylist: allPlaylist, loadMetadataTask: loadMetadataAsTask)
    let playablesManager = PlayablesManager (allPlaylist: allPlaylist, basePlaylist: allPlaylist)
    PlayablesView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings, switchToPlaylistView: $switchToPlaylistView)
}
