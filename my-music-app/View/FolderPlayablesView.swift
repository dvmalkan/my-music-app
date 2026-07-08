import SwiftUI
import Playlist
import SetExpression
import MyUtilLib

// Present all Playables of specified FolderPlaylist in a list view.
struct FolderPlayablesView: View {
    let folderPlaylist: FolderPlaylist?     // Is optional in the case when there are no shared songs
    @State private var textFieldFilterText: String = ""
    @State private var filterText: String = ""
    @State private var folderPlayables: [Playable] = []
    @State private var selectedPlayable: Playable?
    @State private var newURLs: [URL]?
    @State private var showingImporter = false
    private let updateFilterTextDebouncer: Debouncer

    init (folderPlaylist: FolderPlaylist?) {
        self.folderPlaylist = folderPlaylist
        self.updateFilterTextDebouncer = Debouncer (timeInterval: DEBOUNCE_INTERVAL)
    }
    
    var body: some View {
        VStack {
            HStack {
                Spacer ()
                
                Button ("Import Songs", systemImage: "square.and.arrow.down") {
                    showingImporter = true
                }
                
                Spacer ()
                
                EditButton ()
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
            
            List (selection: $selectedPlayable) {
                ForEach (folderPlayables, id: \.self) { playable in
                    HStack {
                        FolderPlayableRow (playable: playable, folderPlayablesView: self)
                    }
                }
                .onDelete (perform: delete)
            }
            .onAppear { loadAndSort () }
            .onReceive (NotificationCenter.default.publisher (for: .folderPlaylistChange)) { notification in
                let folderPlaylistChangeStruct = notification.object as! FolderPlaylistChangeStruct
                if folderPlaylistChangeStruct.folderPlaylist == self.folderPlaylist  {
                    loadAndSort (newURLs: folderPlaylistChangeStruct.newURLs)
                }
            }
        }
        .fileImporter (
            isPresented: $showingImporter,
            allowedContentTypes: [.audio],
            allowsMultipleSelection: true
        ) { result in

            switch result {
            case .success(let urls):
                importAudioFiles (urls)
            case .failure(let error):
                AppLog.error ("Import failed:\(error)")
            }
        }
    }
    
    func getDisplayTitle (playable: Playable) -> String {
        guard let fileURL = playable.playableItem.url else { return playable.playableItem.getTitle () }
        guard let newURLs else { return playable.playableItem.getTitle () }
        
        let fileName = fileURL.deletingPathExtension ().lastPathComponent

        var prefix = ""
        for newURL in newURLs {
            let newURLName = newURL.deletingPathExtension ().lastPathComponent
            if newURLName == fileName {
                prefix = "**new** "
            }
        }
        return prefix + playable.playableItem.getTitle ()
    }
    
    private func loadAndSort (newURLs: [URL]? = nil) {
        self.newURLs = newURLs
        
        var playables: [Playable]
        do {
            // Create a dynamicPlaylist to apply the filterText
            let dynamicPlaylist = try DynamicPlaylist (name: "FolderFilterPlaylist", description: "", basePlaylist: folderPlaylist, filterExpression: filterText)
            
            playables = dynamicPlaylist.getPlayables () ?? []
            
            // Sort by name (case-insensitive)
            folderPlayables = playables.sorted { lhs, rhs in
                let lhsName = getDisplayTitle (playable: lhs)
                let rhsName = getDisplayTitle (playable: rhs)
                return lhsName.localizedCaseInsensitiveCompare (rhsName) == .orderedAscending
            }
        }
        catch {
            folderPlayables = []
        }
    }

    private func delete (at offsets: IndexSet) {
        guard let folderPlaylist else { return }
        var deletedOffsets = IndexSet ()
        for index in offsets {
            let playable = folderPlayables[index]
            if folderPlaylist.delete (playable: playable) {
                deletedOffsets.insert (index)
            }
        }
        folderPlayables.remove (atOffsets: deletedOffsets)
    }
    
    private func importAudioFiles (_ urls: [URL]) {

        let destinationFolderURL = AppFilesAndFolders.shared.audioFolderURL
        var newURLs: [URL] = []
        for url in urls {
            
            if let newURL = FolderPlaylist.importURL (sourceURL: url, destinationFolderURL: destinationFolderURL) {
                newURLs.append (newURL)
            }
        }
        
        if newURLs.count > 0 {
            let playlistManager = PlaylistManager.shared ()
            if let localPlaylist = playlistManager.localPlaylist {
                localPlaylist.refreshOnChange (newURLs: newURLs, propagateChange: true)
            }
        }
    }
    
    private func updateFilterTextDebounced (filterText: String) {
        self.filterText = filterText
        loadAndSort ()
    }
    

} // FolderPlaylistView

#Preview {
    Text("FolderPlaylistView Preview")
}
