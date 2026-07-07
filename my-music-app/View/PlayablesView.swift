//
//  PlayablesView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import MyUtilLib
import SwiftUI
import Playlist

struct PlayablesView: View {
    @Binding var switchToPlaylistView: Bool
    private let playlistManager: PlaylistManager
    @ObservedObject private var playablesManager: PlayablesManager
    private let settings: PlaylistSettings
    
    @State private var filterText: String = ""
    @State private var savedFilterText: String = ""
    
    @State private var currentGroupByString: String

    @State private var creatingDynamicPlaylist = false
    @FocusState private var newDynamicPlaylistTextfieldFocused: Bool
    @State private var dynamicPlaylistName: String = ""
    @State private var inEditMode = false
    
    @State private var showAlert = false
    @State private var alertMessage = ""

    private let buttonIconSize = 30.0
    private let smallIconSize = 20.0
    private let updateFilterTextDebouncer: Debouncer

    // Check link to understand how @Binding needs to be setup without compilation error.
    // https://stackoverflow.com/questions/56973959/swiftui-how-to-implement-a-custom-init-with-binding-variables
    init (playlistManager: PlaylistManager, playablesManager: PlayablesManager, settings: PlaylistSettings, switchToPlaylistView: Binding<Bool>) {
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
        self.settings = settings
        
        self._switchToPlaylistView = switchToPlaylistView
        
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue

        self.updateFilterTextDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
    }
    
    var body: some View {
        // let _ = Self._printChanges ()
        VStack {    // Overall VStack
            ZStack {
                HStack {
                    Button (action: { // Playlist
                        self.switchToPlaylistView = true
                    }) {
                        getImage (playlist: playablesManager.basePlaylist)
                            .resizable()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                            .padding (.leading)
                        Text (getPlaylistPath (playlist: playablesManager.basePlaylist))
                            .foregroundColor (.primary)
                            .font (.body)
                    }
                    
                    Spacer ()
                    
                    Toggle (inEditMode ? "Done" : "Edit", isOn: $inEditMode)
                        .padding (.trailing)
                        .toggleStyle (.button)
                        .disabled (!selectedPlaylistCanBeEdited ())
                        .onChange (of: inEditMode) {
                            withAnimation (.easeInOut) {
                                setEditModeData ()
                            }
                        }
                        .padding (.trailing)
                } // HStack
                GroupByPicker (groupByModel: settings.groupByModel, currentGroupByString: $currentGroupByString)
                    .onChange (of: currentGroupByString) {
                        settings.set (currentGroupByString: currentGroupByString, propagateChange: true)
                    }
            } // ZStack
            
            HStack {
                Spacer ()
                TextField ("", text:$filterText, prompt: Text ("Find"))
                    .padding ()
#if os(iOS)
                    .textInputAutocapitalization (.never)
#endif
                    .disableAutocorrection (true)
                    .border (.blue, width: 1)
                    .clipShape (RoundedRectangle (cornerRadius: 12))
                    .clearableText ($filterText)
                    .alert (alertMessage, isPresented: $showAlert) {
                        Button ("OK", role: .none) { }
                    }
                    .onChange (of: filterText) {
                        updateFilterTextDebouncer.renewInterval ()
                        updateFilterTextDebouncer.handler = {
                            self.updateFilterTextDebounced (filterText: filterText)
                        }
                    }
                    .onChange (of: playablesManager.filterText) {
                        // We need to handle this if playablesManager.filterText is set from outside.
                        if playablesManager.filterText != filterText {
                            filterText = playablesManager.filterText
                        }
                    }
                Spacer ()
                if !inEditMode {
                    Button (action: { // Create Dynamic Playlist
                        creatingDynamicPlaylist = true
                        newDynamicPlaylistTextfieldFocused = true
                    }) {
                        DynamicPlaylist.getDefaultImage ()
                            .resizable()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .padding (.trailing)
                    .disabled (playablesManager.filterText.isEmpty || creatingDynamicPlaylist)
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
                    Button (action: {   // Cancel Edit
                        inEditMode = false
                    }) { // Cancel
                        Image (systemName: "xmark")
                            .resizable ()
                            .frame (width: smallIconSize, height: smallIconSize)
                    }
                    .padding (.trailing)
                }
            } // HStack
            
            HStack {
                if creatingDynamicPlaylist {
                    Spacer ()
                    TextField ("", text:$dynamicPlaylistName, prompt: Text("New Smart Playlist Name"))
                        .padding ()
#if os (iOS)
                        .textInputAutocapitalization (.never)
#endif
                        .disableAutocorrection (true)
                        .clearableText ($dynamicPlaylistName)
                        .overlay(
                            RoundedRectangle (cornerRadius: 10)
                                .stroke (Color.cyan, lineWidth: 2)
                        )
                        .onSubmit {
                            createDynamicPlaylist (name: dynamicPlaylistName)
                        }
                        .focused ($newDynamicPlaylistTextfieldFocused)
                    Button (action: {   // Create/Save
                        createDynamicPlaylist (name: dynamicPlaylistName)
                    }) {
                        Image (systemName: "square.and.arrow.down")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .padding (.trailing)
                    Button (action: {   // Cancel
                        withAnimation (.easeOut) {
                            creatingDynamicPlaylist = false
                            newDynamicPlaylistTextfieldFocused = false
                        }
                    }) {
                        Image (systemName: "xmark")
                            .resizable ()
                            .frame (width: smallIconSize, height: smallIconSize)
                    }
                    .padding (.trailing)
                }   // end of "if creatingDynamicPlaylist"
            } // HStack
            
            ScrollViewReader { scrollviewReader in
                List (playablesManager.getListPlayables (filterText: playablesManager.filterText), id:\.self, selection: $playablesManager.selectedListPlayable) { listPlayable in
                    if showGroupRow (listPlayable: listPlayable, groupBy: playablesManager.groupBy) {
                        GroupRow (playablesManager: playablesManager, listPlayable: listPlayable, groupBy: playablesManager.groupBy, filterText: playablesManager.filterText)
                            .selectionDisabled ()
                            .listRowBackground (getGroupRowColor ())
                    }
                    if groupIsExpanded (listPlayable: listPlayable) {
                        PlayableRow (
                            playablesManager: playablesManager,
                            listPlayable: listPlayable,
                            groupBy: playablesManager.groupBy,
                            showInPlaylist: showInPlaylist ())
                        .id (listPlayable)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                } // List
                .listStyle (.plain)
                .onChange (of: playablesManager.selectedListPlayable) {
                    guard let selectedListPlayable = playablesManager.selectedListPlayable else { return }
                    withAnimation (.easeInOut) {
                        playablesManager.updateForSelectedChange (propagateChange: true)
                    }
                    
                    if !selectedListPlayable.playable.isPlaying () {
                        playSelection (fromStart: true)
                    }
                    if !selectedListPlayable.isVisible {
                        withAnimation (.easeInOut) {
                            scrollviewReader.scrollTo (selectedListPlayable, anchor: .center)
                        }
                    }
                }
                .onAppear  {
                    guard let selectedListPlayable = playablesManager.selectedListPlayable else { return }
                    DispatchQueue.main.async {
                        if !selectedListPlayable.isVisible {
                            scrollviewReader.scrollTo (selectedListPlayable, anchor: .center)
                        }
                    }
                }
            } // ScrollViewReader
            
            VStack {    // Lower lines
                HStack {    // Line 1
                    Button (action: {   // Like Button
                        playablesManager.toggleSelectedLike (propagateChange: true)
                    }) {
                        let imageName = playablesManager.isSelectedLikedImageName ()
                        Image (systemName: imageName)
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                            .scaleEffect (imageName.contains (".fill") ? 1.1 : 1.0)
                            .animation (.spring(response: 0.25, dampingFraction: 0.7), value: imageName)
                            .padding (.leading)
                    }
                    Button (action: {   // Dislike Button
                        playablesManager.toggleSelectedDislike (propagateChange: true)
                    }) {
                        let imageName = playablesManager.isSelectedDislikedImageName ()
                        Image (systemName: imageName)
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                            .scaleEffect (imageName.contains (".fill") ? 1.1 : 1.0)
                            .animation (.spring(response: 0.25, dampingFraction: 0.7), value: imageName)
                    }
                    
                    Spacer ()
                    
                    Button (action: {   // Play Previous Button
                        playablesManager.playPrevious ()
                    }) {
                        Image (systemName: "backward.circle.fill")
                            .resizable ()
                            .frame (width: buttonIconSize * 1.2, height: buttonIconSize * 1.2)
                    }
                    
                    Button (action: {   // Pause or Play Selection Button
                        if playablesManager.isPlaying {
                            playablesManager.pause ()
                        } else {
                            playSelection (fromStart: false)
                        }
                    }) {
                        Image (systemName: playablesManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .resizable()
                            .frame (width: buttonIconSize * 1.2, height: buttonIconSize * 1.2)
                            .animation(.spring (response: 0.25, dampingFraction: 0.8), value: playablesManager.isPlaying)
                    }
                    
                    Button (action: {   // Play Next Button
                        playablesManager.playNext ()
                    }) {
                        Image (systemName: "forward.circle.fill")
                            .resizable ()
                            .frame (width: buttonIconSize * 1.2, height: buttonIconSize * 1.2)
                    }
                    
                    Spacer ()
                    
                    Button (action: {   // Play Previous Group Button
                        playablesManager.playPreviousGroup ()
                    }) {
                        Image (systemName: "arrowshape.turn.up.backward")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .disabled (!hasGroups ())
                    
                    Button (action: {   // Play Next Group Button
                        playablesManager.playNextGroup ()
                    }) {
                        Image (systemName: "arrowshape.turn.up.forward")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                            .padding (.trailing)
                    }
                    .disabled (!hasGroups ())
                }   // HStack Line 1
                    
                HStack { // Line 2
                    Button (action: {   // Collapse all Groups Button
                        withAnimation (.easeInOut) {
                            playablesManager.expandOrCollapseAllGroups (expand: false, propagateChange: true)
                        }
                    }) {
                        Image (systemName: "chevron.up.circle")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                            .padding (.leading)
                    }
                    .disabled (!hasGroups ())
                    
                    Spacer ()
                    
                    if let selectedListPlayable = playablesManager.selectedListPlayable {
                        Text (selectedListPlayable.playable.playableItem.getTitle ())
                            .transition (.opacity)
                            .id ("selected-\(selectedListPlayable.playable.id)")
                            .padding (.leading)
                    } else {
                        Text ("\(getTotalCount ()) songs, Time = \(getTotalDuration ())")
                            .transition (.opacity)
                            .padding (.leading)
                    }
                    
                    Spacer ()
                    
                    Button (action: {   // Expand all Groups Button
                        playablesManager.expandOrCollapseAllGroups (expand: true, propagateChange: true)
                    }) {
                        Image (systemName: "chevron.down.circle")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                            .padding (.trailing)
                    }
                    .disabled (!hasGroups ())
                } // HStack Line 2

#if os(iOS)
                PlayableProgressBar (playablesManager: playablesManager, selection: $playablesManager.selectedListPlayable, isPlaying: $playablesManager.isPlaying)
#endif
            }   // VStack lower lines
            .padding (.horizontal, 2)
            .padding (.top, 4)
            .background (
                RoundedRectangle (cornerRadius: 16, style: .continuous)
                    .fill(Color.secondary.opacity(0.12))
            )
            .overlay (
                RoundedRectangle (cornerRadius: 16, style: .continuous)
                    .stroke (Color.secondary.opacity(0.25), lineWidth: 1)
            )
            .padding (.horizontal, 2)
            .padding (.bottom, 4)
            
        } // VStack Overall
        .onDisappear {
            if inEditMode {
                inEditMode.toggle ()
                setEditModeData ()
            }
        }
    } // Body View
    
    func playSelection (fromStart: Bool) {
        
        if playablesManager.selectedListPlayable == nil {
            let listPlayables = playablesManager.getListPlayables (filterText: playablesManager.filterText)
            if listPlayables.count > 0 {
                playablesManager.selectedListPlayable = listPlayables[0]
            }
        }

        playablesManager.play (fromStart: fromStart)
    }
    
    func getCurrentTime () -> TimeInterval {
        guard let selectedListPlayable = playablesManager.selectedListPlayable else { return 0 }
        return selectedListPlayable.playable.getCurrentTime ()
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
        if let durationString = formatter.string (from: duration) {
            return durationString
        }
        
        return "0"
    }
   
    private func selectedPlaylistCanBeEdited () -> Bool {
        if creatingDynamicPlaylist { return false }
        return !playablesManager.basePlaylist.isReadOnly
        }
    
    private func setEditModeData () {
        playablesManager.setInEditMode (inEditMode: inEditMode)
        if playablesManager.basePlaylistIsDynamic () {
            if inEditMode {
                if let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist {
                    savedFilterText = playablesManager.filterText
                    playablesManager.filterText = dynamicPlaylist.filterExpression ?? ""
                }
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

    private func createDynamicPlaylist (name: String) {
        do {
            try playlistManager.createDynamicPlaylist (
                name: name,
                basePlaylist: playablesManager.basePlaylist,
                filterExpression: playablesManager.filterText, propagateChange: true)
            alertMessage = "Smart Playlist \(dynamicPlaylistName) created"
            showAlert = true
            
            dynamicPlaylistName = ""
            creatingDynamicPlaylist = false
            newDynamicPlaylistTextfieldFocused = false
            playablesManager.filterText = ""
        } catch {
            switch error {
            case let ErrorPlaylistCreate.NullName(value):
                alertMessage = value
                showAlert = true
            case let ErrorPlaylistCreate.AlreadyExists(value):
                alertMessage = value
                showAlert = true
            default:
                alertMessage =  "Smart Playlist Create Failed: \(error)"
                showAlert = true
            }
        }
    }
    
    private func saveDynamicPlaylistFilterExpression () {
        guard let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist else {
            return
        }
        dynamicPlaylist.set (filterExpression: playablesManager.filterText)
        inEditMode = false
    }
    
    private func isDynamicPlaylistEdited () -> Bool {
        guard let dynamicPlaylist = playablesManager.basePlaylist as? DynamicPlaylist else {
            return false
        }
        return dynamicPlaylist.filterExpression == playablesManager.filterText
    }
    
    private func showGroupRow (listPlayable: ListPlayable, groupBy: GroupBy) -> Bool {
        guard let listPlayableGroup = listPlayable.listPlayableGroup else { return false }
        if (groupBy == .Automatic || groupBy == .None) && listPlayable.groupByPropertyValue == nil { return false }
        return listPlayableGroup.from == listPlayable.positionID
    }
    
    private func groupIsExpanded (listPlayable: ListPlayable) -> Bool {
        guard let listPlayableGroup = listPlayable.listPlayableGroup else { return true }
        return listPlayableGroup.isExpanded
    }
    
    private func getRepeatImageName () -> String {
        return playablesManager.repeatCurrent ? "repeat.circle.fill" : "repeat.circle"
    }
    
    private func getGroupRowColor () -> Color {
        return Color.secondary.opacity(0.2)
    }
    
    private func updateFilterTextDebounced (filterText: String) {
        playablesManager.filterText = filterText
        NotificationCenter.default.post (name: .playablesFilterTextChange, object: playablesManager.filterText)
    }
    
    private func hasGroups () -> Bool {
        if playablesManager.groupBy == .None { return false }
        
        let isBasePlaylistStatic = playablesManager.basePlaylist as? StaticPlaylist != nil
        if playablesManager.groupBy == .Automatic && isBasePlaylistStatic && playablesManager.filterText.isEmpty { return false }
        return true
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

