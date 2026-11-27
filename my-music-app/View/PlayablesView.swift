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
    private let appContext: AppContext
    private let actionContext: ActionContext
    private let actionManager: ActionManager
    @ObservedObject private var playablesManager: PlayablesManager
    private let playlistManager: PlaylistManager
    private let settings: PlaylistSettings
    
    @FocusState private var newSmartPlaylistTextfieldFocused: Bool
    
    @State private var filterTextField: String = ""
    @State private var savedFilterText: String = ""

    @State private var currentGroupByString: String

    @State private var creatingSmartPlaylist = false
    @State private var smartPlaylistName: String = ""
    @State private var inEditMode = false
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    @State private var showProUpgrade = false
    
    private let buttonIconSize = 30.0
    private let smallIconSize = 22.0
    private let updateFilterTextDebouncer: Debouncer

    init (appContext: AppContext) {
        self.appContext = appContext
        
        self.actionContext = appContext.actionContext
        self.actionManager = actionContext.actionManager
        self.playlistManager = appContext.playlistManager
        self.playablesManager = appContext.playablesManager
        self.settings = appContext.playlistSettings
        
        self.currentGroupByString = settings.groupByModel.currentGroupBy.rawValue

        self.updateFilterTextDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
    }
    
    var body: some View {
        // let _ = Self._printChanges ()
        VStack {    // Overall VStack
            HStack {
                Spacer ()
                
                TextField ("", text:$filterTextField, prompt: Text ("Find songs"))
                    .padding ()
#if os(iOS)
                    .textInputAutocapitalization (.never)
#endif
                    .disableAutocorrection (true)
                    .border (creatingSmartPlaylist ? .gray : .cyan, width: 1)
                    .clipShape (RoundedRectangle (cornerRadius: 12))
                    .clearableText ($filterTextField)
                    .disabled (creatingSmartPlaylist)
                
                Spacer ()
            }
            
            if !creatingSmartPlaylist {
                HStack {
                    Spacer ()
                    
                    GroupByPicker (groupByModel: settings.groupByModel, currentGroupByString: $currentGroupByString)
                        .onChange (of: currentGroupByString) {
                            do {
                                let action = SetGroupBySettingsAction (groupByString: currentGroupByString)
                                try actionManager.perform (action: action, actionContext: actionContext)
                            } catch {
                                AppLog.error ("Group by set failed. Error: \(error)")
                                alertMessage = "Cannot set Group By to \(currentGroupByString)"
                                showAlert = true
                            }
                        }
                    
                    Spacer ()
                    
                    HStack {
                        Button (action: { // Create Smart Playlist
                            if appContext.subscriptionManager.hasFullAccess {
                                creatingSmartPlaylist = true
                                newSmartPlaylistTextfieldFocused = true
                            } else {
                                showProUpgrade = true
                            }
                        }) {
                            SmartPlaylist.getDefaultImage ()
                                .resizable()
                                .frame (width: buttonIconSize, height: buttonIconSize)
                        }
                        .padding (.trailing)
                        .disabled (playablesManager.filterTextField.isEmpty || inEditMode)
                        
                        if inEditMode && playablesManager.basePlaylistIsSmart () {
                            Button (action: {   // Save
                                saveSmartPlaylistFilterExpression ()
                            }) {
                                Image (systemName: "square.and.arrow.down")
                                    .resizable ()
                                    .frame (width: buttonIconSize, height: buttonIconSize)
                                
                            }
                            .disabled (!isSmartPlaylistEdited ())
                            Button (action: {   // Cancel Edit
                                inEditMode = false
                            }) { // Cancel
                                Image (systemName: "xmark.circle.fill")
                                    .resizable ()
                                    .foregroundStyle (.red)
                                    .frame (width: smallIconSize, height: smallIconSize)
                            }
                            .padding (.trailing)
                        }
                    } // HStack
                } // HStack
            }
            
            if creatingSmartPlaylist {
                HStack {
                    Spacer ()
                    
                    TextField ("", text:$smartPlaylistName, prompt: Text ("New Smart Playlist Name"))
                        .padding ()
#if os (iOS)
                        .textInputAutocapitalization (.never)
#endif
                        .disableAutocorrection (true)
                        .clearableText ($smartPlaylistName)
                        .overlay(
                            RoundedRectangle (cornerRadius: 10)
                                .stroke (Color.cyan, lineWidth: 2)
                        )
                        .onSubmit {
                            createSmartPlaylist (name: smartPlaylistName)
                        }
                        .focused ($newSmartPlaylistTextfieldFocused)
                    
                    Spacer ()
                    
                    Button (action: {   // Create/Save
                        createSmartPlaylist (name: smartPlaylistName)
                    }) {
                        Image (systemName: "square.and.arrow.down")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .padding (.leading)
                    
                    Button (action: {   // Cancel
                        withAnimation (.easeOut) {
                            creatingSmartPlaylist = false
                            newSmartPlaylistTextfieldFocused = false
                        }
                    }) {
                        Image (systemName: "xmark.circle.fill")
                            .resizable ()
                            .foregroundStyle (.red)
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .padding (.trailing)
                    
                } // HStack
            }   // end of "if creatingSmartPlaylist"

            ScrollViewReader { scrollviewReader in
                List (playablesManager.getListPlayables (filterExpression: playablesManager.filterTextField), id:\.self, selection: $playablesManager.selectedListPlayable) { listPlayable in
                    if showGroupRow (listPlayable: listPlayable, groupBy: playablesManager.groupBy) {
                        GroupRow (playablesManager: playablesManager, listPlayable: listPlayable, filterText: playablesManager.filterTextField)
                            .selectionDisabled ()
                            .listRowBackground (getGroupRowColor ())
                    }
                    if groupIsExpanded (listPlayable: listPlayable, groupBy: playablesManager.groupBy) {
                        PlayableRow (
                            playablesManager: playablesManager,
                            listPlayable: listPlayable,
                            groupBy: playablesManager.groupBy,
                            showInPlaylist: showInPlaylist ())
                        .id (listPlayable)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                } // List
                .padding (.top, 4)
                .listStyle (.plain)
                .onChange (of: playablesManager.selectedListPlayable) {
                    guard let selectedListPlayable = playablesManager.selectedListPlayable else { return }
                    withAnimation (.easeInOut) {
                        playablesManager.updateForSelectedChange (propagateChange: true)
                    }
                    
                    if !selectedListPlayable.playable.isPlaying (playContext: playablesManager.playContext) {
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
                        let imageName = playablesManager.getSelectedLikedImageName ()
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
                        let imageName = playablesManager.getSelectedDislikedImageName ()
                        Image (systemName: imageName)
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                            .scaleEffect (imageName.contains (".fill") ? 1.1 : 1.0)
                            .animation (.spring(response: 0.25, dampingFraction: 0.7), value: imageName)
                    }
                    
                    Spacer ()
                    
                    Button (action: {   // Play Previous Button
                        playablesManager.playCurrentOrPrevious ()
                    }) {
                        Image (systemName: "backward.circle.fill")
                            .resizable ()
                            .frame (width: buttonIconSize * 1.2, height: buttonIconSize * 1.2)
                    }
                    
                    Button (action: {   // Pause or Play Selection Button
                        do {
                            let action = PlayPausePlayableAction (userInitiated: true)
                            try actionManager.perform (action: action, actionContext: actionContext)
                        } catch {
                            AppLog.error ("Now Playing play/pause failed. Error: \(error)")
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
                        do {
                            let action = PlayPreviousGroupPlayableAction ()
                            try action.perform (actionContext: appContext.actionContext)
                        } catch {
                            // Not sure what to do, if it fails. We ignore it. The button is already disabled if there is no previous group to play.
                        }
                    }) {
                        Image (systemName: "arrowshape.turn.up.backward")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                    }
                    .disabled (!playablesManager.hasGroups ())
                    
                    Button (action: {   // Play Next Group Button
                        do {
                            let action = PlayNextGroupPlayableAction ()
                            try action.perform (actionContext: appContext.actionContext)
                        } catch {
                            // Not sure what to do, if it fails. We ignore it. The button is already disabled if there is no next group to play.
                        }
                    }) {
                        Image (systemName: "arrowshape.turn.up.forward")
                            .resizable ()
                            .frame (width: buttonIconSize, height: buttonIconSize)
                            .padding (.trailing)
                    }
                    .disabled (!playablesManager.hasGroups ())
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
                    .disabled (!playablesManager.hasGroups ())
                    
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
                    .disabled (!playablesManager.hasGroups ())
                } // HStack Line 2

#if os(iOS)
                PlayableProgressBar (playablesManager: playablesManager, selection: $playablesManager.selectedListPlayable, isPlaying: $playablesManager.isPlaying)
#endif
            }   // VStack lower lines
            .padding (.horizontal, 2)
            .padding (.top, 4)
            .background (
                RoundedRectangle (cornerRadius: 16, style: .continuous)
                    .fill (Color.secondary.opacity(0.12))
            )
            .overlay (
                RoundedRectangle (cornerRadius: 16, style: .continuous)
                    .stroke (Color.secondary.opacity(0.25), lineWidth: 1)
            )
            .padding (.horizontal, 2)
            .padding (.bottom, 4)
            
        } // VStack Overall
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    getImage (playlist: playablesManager.basePlaylist)
                        .resizable ()
                        .frame (width: 28, height: 28)
                        .clipShape (RoundedRectangle(cornerRadius: 5))
                    
                    Text (getPlaylistPath(playlist: playablesManager.basePlaylist))
                        .font (.headline)
                        .lineLimit (1)
                        .truncationMode (.middle)
                }
            }
            ToolbarItem (placement: .topBarTrailing) {
                Toggle (inEditMode ? "Done" : "Edit", isOn: $inEditMode)
                    .toggleStyle(.button)
                    .disabled (!selectedPlaylistCanBeEdited())
                    .onChange (of: inEditMode) {
                        withAnimation (.easeInOut) {
                            setEditModeData ()
                        }
                }
            }
        }
        .alert (alertMessage, isPresented: $showAlert) {
            Button ("OK", role: .none) { }
        }
        .onChange (of: filterTextField) {
            updateFilterTextDebouncer.renewInterval ()
            updateFilterTextDebouncer.handler = {
                self.updateFilterTextDebounced (filterText: filterTextField)
            }
        }
        .onChange (of: playablesManager.filterTextField) {
            // We need to handle this if playablesManager.filterTextField is set from outside.
            if playablesManager.filterTextField != filterTextField {
                filterTextField = playablesManager.filterTextField
            }
        }
        .sheet (isPresented: $showProUpgrade) {
            ProUpgradeView (appContext: appContext, title: "Create New Smart Playlist", canBeDismissed: true)
        }
        .onDisappear {
            if inEditMode {
                inEditMode = false
            }
        }
    } // Body View
    
    func playSelection (fromStart: Bool) {
        if playablesManager.selectedListPlayable == nil {
            let listPlayables = playablesManager.getListPlayables (filterExpression: playablesManager.filterTextField)
            if listPlayables.count > 0 {
                playablesManager.selectedListPlayable = listPlayables[0]
            }
        }

        do {
            try playablesManager.play (fromStart: fromStart)
        } catch {
            // Unexpected error
            alertMessage = "Cannot play selected song. Unexpected error"
            showAlert = true
        }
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
        if creatingSmartPlaylist { return false }
        return !playablesManager.basePlaylist.isReadOnly
        }
    
    private func setEditModeData () {
        playablesManager.setInEditMode (inEditMode: inEditMode)
        if playablesManager.basePlaylistIsSmart () {
            if inEditMode {
                if let smartPlaylist = playablesManager.basePlaylist as? SmartPlaylist {
                    savedFilterText = playablesManager.filterTextField
                    playablesManager.filterTextField = smartPlaylist.filterExpression ?? ""
                }
            } else {
                playablesManager.filterTextField = savedFilterText
                savedFilterText = ""
            }
        }
    }
    
    private func showInPlaylist () -> Bool {
        let staticPlaylist = playablesManager.basePlaylist as? StaticPlaylist
        return inEditMode && staticPlaylist != nil
    }

    private func createSmartPlaylist (name: String) {
        do {
            let action = CreateSmartPlaylistAction (playlistName: name, basePlaylist: playablesManager.basePlaylist, filterExpression: playablesManager.filterTextField)
            try action.perform (actionContext: appContext.actionContext)
            alertMessage = "Smart Playlist \(name) created"
            showAlert = true
            
            smartPlaylistName = ""
            creatingSmartPlaylist = false
            newSmartPlaylistTextfieldFocused = false
            playablesManager.filterTextField = ""
        } catch {
            switch error {
            case let ErrorPlaylist.CreateError(value):
                alertMessage = value
                showAlert = true
            default:
                alertMessage =  "Smart Playlist Create Failed: \(error)"
                showAlert = true
            }
        }
    }
    
    private func saveSmartPlaylistFilterExpression () {
        guard let smartPlaylist = playablesManager.basePlaylist as? SmartPlaylist else {
            return
        }
        smartPlaylist.set (filterExpression: playablesManager.filterTextField)
        inEditMode = false
    }
    
    private func isSmartPlaylistEdited () -> Bool {
        guard let smartPlaylist = playablesManager.basePlaylist as? SmartPlaylist else {
            return false
        }
        return smartPlaylist.filterExpression != playablesManager.filterTextField
    }
    
    private func showGroupRow (listPlayable: ListPlayable, groupBy: GroupBy) -> Bool {
        if (groupBy == .Automatic || groupBy == .None) && listPlayable.groupByPropertyValue == nil { return false }
        guard let listPlayableGroup = listPlayable.listPlayableGroup else { return false }
        return listPlayableGroup.from == listPlayable.positionID
    }
    
    private func groupIsExpanded (listPlayable: ListPlayable, groupBy: GroupBy) -> Bool {
        if (groupBy == .Automatic || groupBy == .None) && listPlayable.groupByPropertyValue == nil { return true }
        guard let listPlayableGroup = listPlayable.listPlayableGroup else { return true }
        return listPlayableGroup.isExpanded
    }
    
    private func getGroupRowColor () -> Color {
        return Color.secondary.opacity(0.2)
    }
    
    private func updateFilterTextDebounced (filterText: String) {
        playablesManager.set (filterTextField: filterTextField, propagateChange: true)
    }
} // PlayablesView

#Preview {
    let appContext = my_music_appApp.getAppContext ()

    PlayablesView (appContext: appContext)
}

