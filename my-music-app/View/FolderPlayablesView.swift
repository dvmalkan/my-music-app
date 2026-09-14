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


// MARK: - Sort Order
fileprivate enum SortOrder: String, CaseIterable {
    case name = "Name"
    case createdDate = "Created Date"
}

// MARK: - Save Settings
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

// MARK: - Folder Playables View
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
        NavigationStack {
            FolderPlayableListView (
                folderPlayables: folderPlayables,
                newURLs: newURLs,
                sortOrder: sortOrder,
                inSelectMode: inSelectMode,
                selectedIDs: $selectedIDs,
                selectedPlayable: $selectedPlayable,
                onToggleSelection: toggleSelection,
                onPreview: playPreview,
                onDelete: { playable in
                    playableToDelete = playable
                    showDeleteAlert = true
                }
            )
            .toolbar {
                ToolbarItem (placement: .topBarLeading) {
                    
                    Menu {
                        Picker ("Sort By", selection: $sortOrder) {
                            ForEach(SortOrder.allCases, id: \.self) { order in
                                Text(order.rawValue)
                                    .tag(order)
                            }
                        }
                        
                        Picker("Order", selection: $sortAscending) {
                            Text("Ascending")
                                .tag(true)
                            
                            Text("Descending")
                                .tag(false)
                        }
                        
                    } label: {
                        Label("Sort", systemImage: "arrow.up.arrow.down")
                    }
                }
                
                ToolbarItem (placement: .principal) {
                    Menu {
                        Button {
                            showFileImporter = true
                        } label: {
                            Label("Import from Files", systemImage: "folder")
                        }
                        
                        Button {
                            importURLString = ""
                            showURLImporter = true
                        } label: {
                            Label("Import from URL", systemImage: "link")
                        }
                        
                    } label: {
                        Text ("Import Songs")
                    }
                }
                
                ToolbarItem (placement: .topBarTrailing) {
                    Button {
                        inSelectMode.toggle()
                        
                        if !inSelectMode {
                            selectedIDs.removeAll()
                        }
                        
                    } label: {
                        Text(inSelectMode ? "Done" : "Select")
                    }
                }
            }
            .searchable (text: $textFieldFilterText, placement: .automatic, prompt: "Find")
            .onChange (of: textFieldFilterText) {
                updateFilterTextDebouncer.renewInterval ()
                updateFilterTextDebouncer.handler = {
                    self.updateFilterTextDebounced (filterText: textFieldFilterText)
                }
            }
            .onChange (of: sortOrder) {
                filterAndSort ()
                SaveSettings.sortOrder = sortOrder
            }
            .onChange (of: sortAscending) {
                filterAndSort ()
                SaveSettings.sortAscending = sortAscending
            }
            .onAppear {
                filterAndSort ()
            }
            .onReceive (NotificationCenter.default.publisher (for: .folderPlaylistChange)) { notification in
                processFolderPlaylistChange (object: notification.object)
            }
            .onReceive (NotificationCenter.default.publisher (for: .finishedPreviewPlaying)) { _ in
                handleFinishedPreviewPlaying ()
            }
            // Prefer safeAreaInset(edge: .bottom) putting the following buttons in a VStack because:
            //  * The list automatically resizes above the bar,
            //  * It behaves correctly with the keyboard,
            //  * It matches Apple's design for bottom toolbars.
            .safeAreaInset (edge: .bottom) {
                if inSelectMode {
                    FolderPlayableSelectionBar (
                        selectedIDs: selectedIDs,
                        onDelete: {
                            confirmDelete = true
                        },
                        onExport: {
                            showExporter = true
                        },
                        confirmDelete: $confirmDelete
                    ) {
                        deleteSelected ()
                    }
                }
            } // safeAreaInset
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
            .alert ("Deleting Song..", isPresented: $showDeleteAlert, presenting: playableToDelete) { playable in
                Button ("Confirm", role: .destructive) {
                    delete (playable: playable)
                    playableToDelete = nil
                }
                Button ("Cancel", role: .cancel) {
                    playableToDelete = nil
                }
            } message: { playable in
                Text ("\(playable.playableItem.getTitle ())")
                    .font (.title)
            }
        } // NavigationStack
        /*
        .toolbar {
            FolderPlayableToolbar (
                sortOrder: $sortOrder,
                sortAscending: $sortAscending,
                inSelectMode: $inSelectMode,
                onImportFiles: {
                    showFileImporter = true
                },
                onImportURL: {
                    importURLString = ""
                    showURLImporter = true
                },
                onToggleSelectMode: {
                    inSelectMode.toggle ()
                    
                    if !inSelectMode {
                        selectedIDs.removeAll ()
                    }
                }
            )
        }
         */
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
            // Create a SmartPlaylist to apply the filterText
            let smartPlaylist = try SmartPlaylist (name: "FolderFilterPlaylist", description: "", basePlaylist: folderPlaylist, filterExpression: filterText)
            
            playables = smartPlaylist.getPlayables () ?? []
            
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

// MARK: - Folder Playable List

private struct FolderPlayableListView: View {

    let folderPlayables: [Playable]
    let newURLs: [URL]
    let sortOrder: SortOrder
    let inSelectMode: Bool

    @Binding var selectedIDs: Set<Playable.ID>
    @Binding var selectedPlayable: Playable?

    let onToggleSelection: (Playable.ID) -> Void
    let onPreview: (Playable) -> Void
    let onDelete: (Playable) -> Void

    var body: some View {

        if inSelectMode {
            List (folderPlayables) { playable in
                HStack {
                    Button {
                        onToggleSelection(playable.id)
                    } label: {
                        Image (systemName: selectedIDs.contains(playable.id) ? "checkmark.circle.fill" : "circle")
                    }
                    .buttonStyle (.plain)

                    FolderPlayableRow (
                        playable: playable,
                        firstLine: playable.getDisplayTitle (newURLs: newURLs),
                        secondLine: playable.getSecondLine (sortOrder: sortOrder)
                    )
                }
                .contentShape (Rectangle ())
                .onTapGesture {
                    onToggleSelection (playable.id)
                }
            }
        } else {
            List (selection: $selectedPlayable) {
                ForEach (folderPlayables, id: \.self) { playable in
                    HStack {
                        FolderPlayableRow (
                            playable: playable,
                            firstLine: playable.getDisplayTitle (newURLs: newURLs),
                            secondLine: playable.getSecondLine (sortOrder: sortOrder)
                        )
                        .swipeActions (edge: .leading, allowsFullSwipe: false) {
                            // Swipe Right - Preview.
                            Button {
                                onPreview (playable)
                            } label: {
                                Label ("Preview", systemImage: "play.fill")
                            }
                            .tint (.green)

                            // Swipe Right - Edit.
                            Button {
                                // TBD: edit(playable)
                            } label: {

                                Label ("Edit", systemImage: "pencil")
                            }
                            .tint (.blue)
                        }
                        .swipeActions (edge: .trailing, allowsFullSwipe: true) {

                            // Swipe Left - Delete.
                            Button(role: .destructive) {
                                onDelete (playable)
                            } label: {
                                Label ("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }
} // FolderPlayableListView


private struct FolderPlayableToolbar: ToolbarContent {

    @Binding var sortOrder: SortOrder
    @Binding var sortAscending: Bool
    @Binding var inSelectMode: Bool

    let onImportFiles: () -> Void
    let onImportURL: () -> Void
    let onToggleSelectMode: () -> Void


    var body: some ToolbarContent {

        ToolbarItemGroup (placement: .topBarTrailing) {

            Menu {
                Picker ("Sort By", selection: $sortOrder) {

                    ForEach (SortOrder.allCases, id: \.self) { order in
                        Text (order.rawValue)
                            .tag (order)
                    }
                }

                Picker ("Order", selection: $sortAscending) {
                    Text ("Ascending")
                        .tag (true)

                    Text ("Descending")
                        .tag (false)
                }

            } label: {

                Label ("Sort", systemImage: "arrow.up.arrow.down")
            }


            Menu {
                Button {
                    onImportFiles ()
                } label: {
                    Label ("Import from Files", systemImage: "folder")
                }

                Button {
                    onImportURL ()
                } label: {
                    Label ("Import from URL", systemImage: "link")
                }
            } label: {
                Label ("Import Songs", systemImage: "plus")
            }


            Button {
                onToggleSelectMode ()
            } label: {

                Text (inSelectMode ? "Done" : "Select")
            }
        }
    }
} // FolderPlayableToolbar


// MARK: - Selection Bar

private struct FolderPlayableSelectionBar: View {

    let selectedIDs: Set<Playable.ID>

    let onDelete: () -> Void
    let onExport: () -> Void

    @Binding var confirmDelete: Bool

    let confirmDeleteAction: () -> Void


    var body: some View {

        HStack {
            Button ("Delete", systemImage: "trash", role: .destructive) {
                onDelete ()
            }
            .disabled (selectedIDs.isEmpty)
            .confirmationDialog ("", isPresented: $confirmDelete) {

                Button ("Delete Selected Songs?") {
                    confirmDeleteAction ()
                }
            }

            Spacer()

            Button ("Export") {
                onExport ()
            }
            .disabled (selectedIDs.isEmpty)

            Spacer ()
        }
        .padding ()
        .background (.bar)
    }
} // FolderPlayableSelectionBar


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
