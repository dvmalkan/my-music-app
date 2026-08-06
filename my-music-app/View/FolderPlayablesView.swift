//
//  FolderPlayablesView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 06/24/26.
//
import SwiftUI
import Playlist
import SetExpression
import MyUtilLib

fileprivate enum SortOrder: String {
    case name = "Name"
    case createdDate = "Created Date"
}

fileprivate class SaveSettings {

    private static let sortOrderKey = "localFolderSortOrder"
    private static let sortAscendingKey = "localFolderSortAscending"

    static var sortOrder: SortOrder {
        get {
            let raw = UserDefaults.standard.string (forKey: sortOrderKey) ?? SortOrder.name.rawValue
            return SortOrder (rawValue: raw) ?? .name
        }
        set {
            UserDefaults.standard.set (newValue.rawValue, forKey: sortOrderKey)
        }
    }
    
    static var sortAscending: Bool {
        get {
            let sortAscending = UserDefaults.standard.bool (forKey: sortAscendingKey)
            return sortAscending
        }
        set {
            UserDefaults.standard.set (newValue, forKey: sortAscendingKey)
        }
    }
} // SaveSettings

// Present all Playables of specified FolderPlaylist in a list view.
struct FolderPlayablesView: View {
    private let appContext: AppContext
    private let actionContext: ActionContext
    private let folderPlaylist: FolderPlaylist?     // Is optional in the case when there are no shared songs
    @State private var textFieldFilterText: String = ""
    @State private var filterText: String = ""
    @State private var folderPlayables: [Playable] = []
    @State private var newURLs: [URL]
    
    @State private var showFileImporter = false
    @State private var showURLImporter = false
    @State private var importURLString = ""
    @State private var showExporter = false

    @State private var confirmDelete = false        // Used when deleting a selected set of playables
    @State private var showDeleteAlert = false      // Used when deleting using left swipe
    @State private var playableToDelete: Playable?
    
    private let updateFilterTextDebouncer: Debouncer
    private let filterAndSortDebouncer: Debouncer

    @State private var inSelectMode = false
    @State private var selectedIDs = Set<Playable.ID>() // Used when inSelectMode is true
    @State private var selectedPlayable: Playable?      // Used when inSelectMode is false
    
    @State private var sortOrder: SortOrder
    @State private var sortAscending: Bool
    
    @State private var showMessageAlert = false
    @State private var alertMessage = ""
    
    @State private var showPreviewAlert = false
    @State private var previewingPlayable: Playable?

    init (appContext: AppContext) {
        self.appContext = appContext
        self.actionContext = appContext.actionContext
        self.folderPlaylist = appContext.playlistManager.localFolderPlaylist
        self.updateFilterTextDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
        self.filterAndSortDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
        self.newURLs = []
        
        self.sortOrder = SaveSettings.sortOrder
        self.sortAscending = SaveSettings.sortAscending
    }
    
    var body: some View {
        VStack {
            HStack {
                Menu {
                    Picker ("Sort By", selection: $sortOrder) {
                        Text ("Name").tag(SortOrder.name)
                        Text ("Created").tag(SortOrder.createdDate)
                    }
                    
                    Divider()
                    
                    Picker ("Order", selection: $sortAscending) {
                        Text ("Ascending").tag(true)
                        Text ("Descending").tag(false)
                    }
                } label: {
                    Image (systemName: "arrow.up.arrow.down.circle")
                        .font (.title2)
                }
                .padding (.leading)
                .onChange (of: sortOrder) {
                    filterAndSort ()
                    SaveSettings.sortOrder = sortOrder
                }
                .onChange (of: sortAscending) {
                    filterAndSort ()
                    SaveSettings.sortAscending = sortAscending
                }
                Spacer ()
                
                Menu {
                    Button ("Import from Files") {
                        showFileImporter = true
                    }
                    Button("Import from URL") {
                        importURLString = ""
                        showURLImporter = true
                    }
                } label: {
                    Text ("Import Songs")
                    Image (systemName: "square.and.arrow.down")
                        .font (.title2)
                }
                .disabled (inSelectMode)

                Spacer ()
                
                Toggle (inSelectMode ? "Done" : "Select", isOn: Binding (
                    get: { inSelectMode },
                    set: { newValue in
                        withAnimation (.easeInOut) {
                            inSelectMode = newValue
                        }
                    }
                ))
                .toggleStyle (.button)
                .padding (.trailing)

            } // HStack
            
            HStack {
                Spacer ()
                TextField ("", text:$textFieldFilterText, prompt: Text("Find"))
                    .padding ()
#if os(iOS)
                    .textInputAutocapitalization (.never)
#endif
                    .disableAutocorrection (true)
                    .border (.blue, width: 1)
                    .clipShape (RoundedRectangle (cornerRadius: 12))
                    .clearableText ($textFieldFilterText)
                    .onChange (of: textFieldFilterText) {
                        updateFilterTextDebouncer.renewInterval ()
                        updateFilterTextDebouncer.handler = {
                            self.updateFilterTextDebounced (filterText: textFieldFilterText)
                        }
                    }
                Spacer ()
            } // HStack
            
            if inSelectMode {
                List (folderPlayables) { playable in
                    HStack {
                        Button {
                            toggleSelection (playable.id)
                        } label: {
                            Image (systemName: selectedIDs.contains (playable.id) ? "checkmark.circle.fill" : "circle")
                        }
                        .buttonStyle (.plain)
                        
                        FolderPlayableRow (playable: playable, firstLine: playable.getDisplayTitle (newURLs: self.newURLs), secondLine: playable.getSecondLine (sortOrder: sortOrder))
                    } // HStack
                    .contentShape (Rectangle ())
                    .onTapGesture {
                        toggleSelection (playable.id)
                    }
                }
                .onAppear { filterAndSort () }
                .onReceive (NotificationCenter.default.publisher (for: .folderPlaylistChange)) { notification in
                    processFolderPlaylistChange (object: notification.object)
                }
            }
            else {  // Not inSelectMode
                List (selection: $selectedPlayable) {
                    ForEach (folderPlayables, id: \.self) { playable in
                        HStack {
                            FolderPlayableRow (playable: playable, firstLine: playable.getDisplayTitle (newURLs: self.newURLs), secondLine: playable.getSecondLine (sortOrder: sortOrder))
                                .swipeActions (edge: .leading, allowsFullSwipe: false) { // Swipe Right
                                    Button {
                                        playPreview (playable: playable)
                                    } label: {
                                        Label ("Preview", systemImage: "play.fill")
                                    }
                                    .tint (.green)
                                    Button {
                                        // TBD.. edit(playable)
                                    } label: {
                                        Label ("Edit", systemImage: "pencil")
                                    }
                                    .tint (.blue)
                                } // Swipe Right
                                .swipeActions (edge: .trailing, allowsFullSwipe: true) { // Swipe Left
                                    Button (role: .destructive) {
                                        showDeleteAlert = true
                                        playableToDelete = playable
                                    } label: {
                                        Label ("Delete", systemImage: "trash")
                                    }
                                } // Swipe Left
                        } // HStack
                    }
                } // List
                .onAppear { filterAndSort () }
                .onReceive (NotificationCenter.default.publisher (for: .folderPlaylistChange)) { notification in
                    processFolderPlaylistChange (object: notification.object)
                }
            }
        } // VStack

        // Prefer safeAreaInset(edge: .bottom) putting the following buttons in a VStack because:
        //  * The list automatically resizes above the bar,
        //  * It behaves correctly with the keyboard,
        //  * It matches Apple's design for bottom toolbars.
        .safeAreaInset (edge: .bottom) {
            if inSelectMode {
                HStack {
                    Button ("Delete", systemImage: "trash", role: .destructive) {
                        confirmDelete = true
                    }
                    .disabled (selectedIDs.isEmpty)
                    .confirmationDialog ("", isPresented: $confirmDelete ) {
                        Button ("Delete Selected Songs?") {
                            deleteSelected ()
                        }
                    }

                    Spacer()
                    
                    Button ("Export") {
                        showExporter = true
                    }
                    .disabled (selectedIDs.isEmpty)
                    
                    Spacer()
                }
                .padding ()
                .background (.bar)
            } // HStack
        } // SafeAreaInset
        .sheet (isPresented: $showFileImporter) {
            ImportFileView { urls in
                Task {
                    let messages = await importAudioFiles (urls: urls)
                    let combinedMessage = combineMessages (messages: messages)
                    if let combinedMessage {
                        alertMessage = combinedMessage
                        showMessageAlert = true
                    }
                }
            }
        }
        .sheet (isPresented: $showURLImporter) {
            ImportURLView { url in
                Task {
                    let messages = await importAudioFiles (urls: [url])
                    let combinedMessage = combineMessages (messages: messages)
                    if let combinedMessage {
                        alertMessage = combinedMessage
                        showMessageAlert = true
                    }
                }
            }
        }
        .sheet (isPresented: $showExporter) {
            ExportFileView { destinationFolder, exportPolicy in
                let messages = exportAudioFiles (selectedIDs: selectedIDs, destinationFolder: destinationFolder, exportPolicy: exportPolicy)
                let combinedMessage = combineMessages (messages: messages)
                if let combinedMessage {
                    alertMessage = combinedMessage
                    showMessageAlert = true
                }
            }
        }
        .alert (alertMessage, isPresented: $showMessageAlert) {
            Button ("OK", role: .none) { }
        }
        .alert ("Preview", isPresented: $showPreviewAlert, presenting: previewingPlayable) { playable in
            Button ("Stop", role: .none) {
                stopPreview (playable: playable)
            }
        } message: { playable in
            Text ("Previewing: \(playable.playableItem.getTitle ())")
        }
        .alert ("Delete Song?", isPresented: $showDeleteAlert, presenting: playableToDelete) { playable in
            Button ("Delete", role: .destructive) {
                delete (playable: playable)
                playableToDelete = nil
            }
            Button ("Cancel", role: .cancel) {
                playableToDelete = nil
            }
        } message: { playable in
            Text ("Are you sure you want to delete: \(playable.playableItem.getTitle ())?")
        }
        .onAppear {
            NotificationCenter.default.addObserver (forName: .finishedPreviewPlaying, object: nil, queue: .main) { _ in
                handleFinishedPreviewPlaying ()
            }
        }
        .onDisappear {
            NotificationCenter.default.removeObserver (self, name: .finishedPreviewPlaying, object: nil)
        }
        
    } // body
    
    private func toggleSelection (_ id: Playable.ID) {
        if selectedIDs.contains (id) {
            selectedIDs.remove (id)
        } else {
            selectedIDs.insert (id)
        }
    }
    
    private func scheduleFilterAndSort () {
        filterAndSortDebouncer.renewInterval ()
        filterAndSortDebouncer.handler = {
            self.filterAndSort ()
        }
    }
    
    private func filterAndSort () {
        var playables: [Playable]
        do {
            // Create a dynamicPlaylist to apply the filterText
            let dynamicPlaylist = try DynamicPlaylist (name: "FolderFilterPlaylist", description: "", basePlaylist: folderPlaylist, filterExpression: filterText)
            
            playables = dynamicPlaylist.getPlayables () ?? []
            
            // Sort by name (case-insensitive)
            folderPlayables = playables.sorted { lhs, rhs in
                var lhsString: String?
                var rhsString: String?
                switch sortOrder {
                case .name:
                    lhsString = lhs.playableItem.getTitle ()
                    rhsString = rhs.playableItem.getTitle ()
                case .createdDate:
                    lhsString = lhs.playableItem.getProperty (property: .CreateTime)
                    rhsString = rhs.playableItem.getProperty (property: .CreateTime)
                }
                var comparisonResult: ComparisonResult
                if let lhsString {
                    if let rhsString {
                        comparisonResult = lhsString.localizedCaseInsensitiveCompare (rhsString)
                    } else {
                        comparisonResult = .orderedAscending
                    }
                } else {
                    if rhsString != nil {
                        comparisonResult = .orderedDescending
                    } else {
                        comparisonResult = .orderedSame
                    }
                }
                return sortAscending ? comparisonResult == .orderedAscending : comparisonResult == .orderedDescending
            } // Completion
        }
        catch {
            folderPlayables = []
        }
    }
    
    private func playPreview (playable: Playable) {
        do {
            let action = PreviewPlayAction (playable: playable)
            try actionContext.actionManager.perform (action: action, actionContext: actionContext)
            showPreviewAlert = true
            previewingPlayable = playable
        } catch {
            AppLog.error ("PlayPreview failed. Error: \(error)")
        }
    }
    
    private func stopPreview (playable: Playable) {
        do {
            let action = PreviewStopAction (playable: playable)
            try actionContext.actionManager.perform (action: action, actionContext: actionContext)
        } catch {
            AppLog.error ("StopPreview failed. Error: \(error)")
        }
    }

    private func handleFinishedPreviewPlaying () {
        if let previewingPlayable {
            stopPreview (playable: previewingPlayable)
            showPreviewAlert = false
        }
    }
    
    private func delete (playable: Playable) {
        do {
            guard let folderPlaylist else { return }
            let action = DeletePlayableAction (folderPlaylist: folderPlaylist, playableKey: playable.key)
            try actionContext.actionManager.perform (action: action, actionContext: actionContext)

            if self.selectedPlayable == playable {
                // Clear selectedPlayable - as it is no longer valid
                self.selectedPlayable = nil
            }
        } catch {
            AppLog.error ("Delete playable failed. Error: \(error)")
        }
    }
    
    private func deleteSelected () {
        guard let folderPlaylist else { return }
        for id in self.selectedIDs {
            if let playable = folderPlayables.first (where: { $0.id == id }) {
                do {
                    let action = DeletePlayableAction (folderPlaylist: folderPlaylist, playableKey: playable.key)
                    try actionContext.actionManager.perform (action: action, actionContext: actionContext)
                } catch {
                    AppLog.error ("Delete playable failed. Error: \(error)")
                }
            }
        }
        
        // Clear out the selectedIDs - as they are no longer valid
        self.selectedIDs = []
    }
    
    private func importAudioFiles (urls: [URL]) async -> [String] {
        var messages: [String] = []

        guard let folderPlaylist else { return messages }
        
        for url in urls {
            do {
                let action = ImportAudioFileAction (folderPlaylist: folderPlaylist, sourceURL: url)
                try await actionContext.actionManager.performAsync (action: action, actionContext: actionContext)
                messages.append ("Imported: \(url.lastPathComponent)")
            } catch {
                let message = "Failed to import: \(url.lastPathComponent). Error: \(error)"
                AppLog.error (message)
                messages.append (message)
            }
        }
        return messages
    }
    
    private func exportAudioFiles (selectedIDs: Set<Playable.ID>, destinationFolder: URL, exportPolicy: ExportPolicy) -> [String] {
        var messages: [String] = []
        
        guard let folderPlaylist else { return messages }
        
        for id in self.selectedIDs {
            if let playable = folderPlayables.first (where: { $0.id == id }) {
                do {
                    let action = ExportAudioFileAction (folderPlaylist: folderPlaylist, playableKey: playable.key, destinationFolder: destinationFolder, exportPolicy: exportPolicy)
                    try actionContext.actionManager.perform (action: action, actionContext: actionContext)
                    messages.append ("Exported: \(playable.playableItem.getTitle ())")
                } catch {
                    let message = "Failed to export: \(playable.playableItem.getTitle ()). Error:\(error)"
                    AppLog.error (message)
                    messages.append (message)
                }
            }
        }
        return messages
    }
    
    private func updateFilterTextDebounced (filterText: String) {
        self.filterText = filterText
        filterAndSort ()
    }
    
    private func processFolderPlaylistChange (object: Any?) {
        if let folderPlaylistChangeStruct = object as? FolderPlaylistChangeStruct {
            if folderPlaylistChangeStruct.folderPlaylistID == self.folderPlaylist?.id {
                if let newURL = folderPlaylistChangeStruct.newURL {
                    if !self.newURLs.contains (newURL) {
                        self.newURLs.append (newURL)
                    }
                }
            }
        }
        scheduleFilterAndSort ()
    }
    
    private func combineMessages (messages: [String]) -> String? {
        var combinedMessage: String = ""
        for message in messages {
            combinedMessage = "\(combinedMessage)\(message)\n"
        }
        return combinedMessage
    }
    
} // FolderPlaylistView


// Extension functions on Playable - used only in context of FolderPlayablesView.
extension Playable {

    fileprivate func getDisplayTitle (newURLs: [URL]?) -> String {
        guard let fileURL = self.playableItem.url else { return self.playableItem.getTitle () }
        guard let newURLs else { return self.playableItem.getTitle () }
        
        let fileName = fileURL.deletingPathExtension ().lastPathComponent

        var suffix = ""
        for newURL in newURLs {
            let newURLName = newURL.deletingPathExtension ().lastPathComponent
            if newURLName == fileName {
                suffix = "✨"
            }
        }
        return self.playableItem.getTitle () + suffix
    }
    
    fileprivate func getSecondLine (sortOrder: SortOrder) -> String {
        switch sortOrder {
        case .name:
            guard let fileURL = self.playableItem.url else { return "" }
            let fileName = fileURL.deletingPathExtension ().lastPathComponent
            return fileName
        case .createdDate:
            guard let dateProperty = self.playableItem.getProperty (property: .CreateTime) else { return "" }
            
            let isoFormatter = ISO8601DateFormatter()

            if let date = isoFormatter.date (from: dateProperty) {
                let displayString = date.formatted (
                    .dateTime
                        .year ()
                        .month (.abbreviated)
                        .day ()
                        .hour ()
                        .minute ()
                )

                return displayString
            }
            // Return original dateProperty string, if the formatting fails.
            return dateProperty
        }
    }
    
} // Playable Extension

#Preview {
    Text("FolderPlaylistView Preview")
}
