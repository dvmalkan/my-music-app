import SwiftUI
import Playlist
import MyUtilLib

// Present all Playables of specified FolderPlaylist in a list view.
struct FolderPlayablesView: View {
    let folderPlaylist: FolderPlaylist?     // Is optional in the case when there are no shared songs
    @State private var folderPlayables: [Playable] = []
    @State private var selectedPlayable: Playable?
    @State private var newURLs: [URL]?
    @State private var showingImporter = false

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
        let playables = folderPlaylist?.getPlayables () ?? []
        self.newURLs = newURLs
        
        // Sort by name (case-insensitive)
        folderPlayables = playables.sorted { lhs, rhs in
            let lhsName = getDisplayTitle (playable: lhs)
            let rhsName = getDisplayTitle (playable: rhs)
            return lhsName.localizedCaseInsensitiveCompare (rhsName) == .orderedAscending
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
    
} // FolderPlaylistView

#Preview {
    Text("FolderPlaylistView Preview")
}
