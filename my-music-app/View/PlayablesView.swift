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
    private let playlistManager: PlaylistManager
    @ObservedObject private var playablesManager: PlayablesManager
    private let settings: PlaylistSettings
    
    @ObservedObject private var groupByModel: GroupByModel
    @State private var currentGroupByString: String

    @State private var sortOrder: PlayableSortOrder = PlayableSortOrder.Ascending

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
    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager, settings: PlaylistSettings, switchToPlaylistView: Binding<Bool>) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
        self.settings = settings
        
        self._switchToPlaylistView = switchToPlaylistView

        self.groupByModel = settings.groupByModel
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue
        
        self.playablesManager.set (groupBy: settings.groupByModel.currentGroupBy)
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
                        .frame (width: buttonIconSize, height: buttonIconSize)
                        .padding(.leading)
                    Text (getPlaylistPath (playlist: playablesManager.basePlaylist))
                        .foregroundColor (.primary)
                        .font (.body)
                }
                .padding (.leading)
                Spacer ()
                if selectedPlaylistCanBeEdited () { // Decide whether to show the Edit toggle button or not.
                    Toggle (inEditMode ? "Done" : "Edit", isOn: $inEditMode)
                        .padding(.trailing)
                        .toggleStyle (.button)
                        .onChange (of: inEditMode) {
                            setEditModeData ()
                        }
                }
            } // HStack
            HStack {
                Spacer ()
                TextField ("", text:$playablesManager.filterText, prompt: Text ("Find"))
                    .onReceive (
                        // This is the equivalent of onChange on the filterText.
                        // The difference is that we wait for 2 seconds, before reacting to filterText
                        // change. Thus listeners to the Notification below get a delayed message.
                        // Note that this makes no difference to the PlayablesView List rebuilding.
                        // It rebuilds everytime filterText is changed in the TextField. This is
                        // because the PlayablesView reacts to any change to playablesManager.
                        playablesManager.$filterText.debounce (for: .seconds(2), scheduler: DispatchQueue.main)) { _ in
                            NotificationCenter.default.post (name: .playablesFilterTextChange, object: playablesManager.filterText)
                        }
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
                if !playablesManager.filterText.isEmpty && !inEditMode && !creatingDynamicPlaylist {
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
                List (playablesManager.getListPlayables (filterText: playablesManager.filterText), id:\.self, selection: $playablesManager.selectedListPlayable) { listPlayable in
                    if self.groupByModel.currentGroupBy != .Name && isStart (listPlayable: listPlayable) {
                        GroupRow (playablesManager: playablesManager, listPlayable: listPlayable, groupBy: groupByModel.currentGroupBy)
                     }
                    if groupIsExpanded (listPlayable: listPlayable) {
                        PlayableRow (
                            playablesManager: playablesManager,
                            listPlayable: listPlayable,
                            showInPlaylist: showInPlaylist ())
                        .id (listPlayable.id)
                    }
                 } // List
                .listStyle (.plain)
                .onChange (of: playablesManager.selectedListPlayable) {
                    guard let selectedListPlayable = playablesManager.selectedListPlayable else { return }
                    if !selectedListPlayable.playable.isPlaying () {
                        playSelection (fromStart: true)
                    }
                    if !selectedListPlayable.isVisible {
                        scrollviewReader.scrollTo (selectedListPlayable.id, anchor: .center)
                    }
                    // debugPrint ("Selection Id = \(playablesManager.selectedListPlayable?.id)")
                    // let filterMessage = selection!.filterMessage ?? ""
                    // debugPrint ("Filter Message = \(filterMessage)")
                }
                .onChange (of: currentGroupByString) {
                    guard let selectedListPlayable = playablesManager.selectedListPlayable else { return }
                    scrollviewReader.scrollTo (selectedListPlayable.id, anchor: .center)
                }
                .onChange (of: sortOrder) {
                    guard let selectedListPlayable = playablesManager.selectedListPlayable else { return }
                    scrollviewReader.scrollTo (selectedListPlayable.id, anchor: .center)
                }
                .onAppear () {
                    self.settings.set (lastPlaylist: playablesManager.basePlaylist)
                    if firstTime && playablesManager.selectedListPlayable != nil {
                        playSelection (fromStart: true)
                        firstTime.toggle ()
                    }
                }
            } // ScrollViewReader
            
            HStack {
                GroupByPicker (groupByModel: groupByModel, currentGroupByString: $currentGroupByString)
                    .onChange (of: currentGroupByString) {
                        groupByModel.setCurrentFrom (rawValue: currentGroupByString)
                        playablesManager.set (groupBy: groupByModel.currentGroupBy, propagateChange: true)

                        groupByModel.broadcastChange ()
                    }
                Button (action: {   // Sort Button
                    sortOrder = sortOrder.getNext ()
                    playablesManager.set (sortOrder: sortOrder, propagateChange: true)
                }) {
                    Image (systemName: sortOrder.getDisplayImageName ())
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
                Spacer ()
                Button (action: {   // Repeat Button
                    playablesManager.toggleRepeat (propagateChange: true)
                }) {
                    Image (systemName: getRepeatImageName ())
                        .resizable ()
                        .frame (width: buttonIconSize, height: buttonIconSize)
                }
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
                            playablesManager.playPreviousGroup (groupByModel: groupByModel)
                        } else if gestures.first != nil {
                            playablesManager.playPrevious ()
                        }
                    })
                Button (action: {   // Pause or Play Selection Button
                    if playablesManager.isPlaying {
                        playablesManager.pause ()
                    } else {
                        playSelection (fromStart: false)
                    }
                }) {
                    Image (systemName: playablesManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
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
                            playablesManager.playNextGroup (groupByModel: groupByModel)
                        } else if gestures.first != nil {
                            playablesManager.playNext ()
                        }
                    })
                Spacer ()
            } // HStack
            
            PlayableProgressBar (selection: $playablesManager.selectedListPlayable, isPlaying: $playablesManager.isPlaying)
            HStack {
                let selectedListPlayable = playablesManager.selectedListPlayable
                if selectedListPlayable != nil {
                    Text ("\(selectedListPlayable!.playable.name)")
                        .padding (.leading)
                } else {
                    Text ("\(getTotalCount ()) songs, Time = \(getTotalDuration ())")
                        .padding (.leading)
                }
                Spacer ()
            }
        } // VStack
        .onDisappear {
            if inEditMode {
                inEditMode.toggle ()
                setEditModeData ()
            }

            /*
            if selection != nil {
                selection!.removeObserver (observer: playableViewObserver!)
                selection!.stop ()
            }
            selection = nil
             */
        }
    } // Body View
    
    func playSelection (fromStart: Bool) {
        let listPlayables = playablesManager.getListPlayables (filterText: playablesManager.filterText)
        if playablesManager.selectedListPlayable == nil && listPlayables.count > 0 {
            playablesManager.selectedListPlayable = listPlayables[0]
        }

        playablesManager.play (fromStart: fromStart)
            
        /*
        if getCurrentTime () == 0 {
            let speechSynthesizerHandler = SpeechSynthesizerHandler ()
            speechSynthesizerHandler.speakInIndianEnglish (text: "Now Playing \(selection.name)")
        }
         */
    }
    
    func getCurrentTime () -> TimeInterval {
        let selectedListPlayable = playablesManager.selectedListPlayable
        if selectedListPlayable != nil {
            return selectedListPlayable!.playable.getCurrentTime ()
        }
        return 0
    }
    
    private func getTotalCount () -> Int {
        guard let playables = playablesManager.getPlayables () else { return 0 }
        return playables.count
    }
    
    private func getTotalDuration () -> String {
         var duration: TimeInterval = 0
        
        guard let playables = playablesManager.getPlayables () else { return "" }
         for playable in playables {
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
                savedFilterText = playablesManager.filterText
                playablesManager.filterText = dynamicPlaylist!.filterExpression ?? ""
            } else {
                playablesManager.filterText = savedFilterText
                savedFilterText = ""
            }
        }
    }
    
    private func showInPlaylist () -> Bool {
        let staticPlaylist = playablesManager.basePlaylist as? StaticPlaylist
        return inEditMode && staticPlaylist != nil
    }

    private func createDynamicPlaylist () {
        do {
            try playlistManager.createDynamicPlaylist (
                name: dynamicPlaylistName,
                basePlaylist: playablesManager.basePlaylist,
                filterExpression: playablesManager.filterText)
            alertMessage = "Playlist \(dynamicPlaylistName) created"
            showAlert = true
            
            dynamicPlaylistName = ""
            creatingDynamicPlaylist = false
            newDynamicPlaylistTextfieldFocused = false
            playablesManager.filterText = ""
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
        dynamicPlaylist.setFilterExpression (filterExpression: playablesManager.filterText)
        inEditMode = false
    }
    
    private func isDynamicPlaylistEdited () -> Bool {
        guard let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist else {
            return false
        }
        return dynamicPlaylist.filterExpression == playablesManager.filterText
    }
    
    private func revertDynamicPlaylistFilterExpression () {
        guard let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist else {
            return
        }
        return playablesManager.filterText = dynamicPlaylist.filterExpression ?? ""
    }

    private func isStart (listPlayable: ListPlayable) -> Bool {
        guard let listPlayableGroup = listPlayable.listPlayableGroup else { return false }
        return listPlayableGroup.from == listPlayable.id
    }
    
    private func groupIsExpanded (listPlayable: ListPlayable) -> Bool {
        guard let listPlayableGroup = listPlayable.listPlayableGroup else { return true }
        return listPlayableGroup.isExpanded
    }
    
    private func getRepeatImageName () -> String {
        return playablesManager.repeatCurrent ? "repeat.circle.fill" : "repeat.circle"
    }
    
} // PlayableView

public extension Notification.Name {
    static let playablesFilterTextChange = Notification.Name ("playablesFilterTextChange")
}

#Preview {
    @Previewable @State var switchToPlaylistView = false
    let settings = PlaylistSettings.shared ()
    let playlistManager = PlaylistManager.shared ()
    let playablesManager = PlayablesManager.shared ()
    PlayablesView (playlistManager: playlistManager, playablesManager: playablesManager, settings: settings, switchToPlaylistView: $switchToPlaylistView)
}
