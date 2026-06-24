import SwiftUI
import Playlist

// Present all Playables of specified FolderPlaylist in a list view.
struct FolderPlayablesView: View {
    let folderPlaylist: FolderPlaylist?     // Is optional in the case when there are no shared songs
    @State private var folderPlayables: [Playable] = []
    @State private var selectedPlayable: Playable?
    @State private var newURLs: [URL]?

    var body: some View {
        List (selection: $selectedPlayable) {
            ForEach (folderPlayables, id: \.self) { playable in
                HStack {
                    FolderPlayableRow (playable: playable, folderPlayablesView: self)
                }
            }
            .onDelete (perform: delete)
        }
        .navigationTitle (folderPlaylist?.name ?? "No Shared Songs")
        .toolbar { EditButton () }
        .onAppear { loadAndSort () }
        .onReceive (NotificationCenter.default.publisher(for: .folderPlaylistChange)) { notification in
            let folderPlaylistChangeStruct = notification.object as! FolderPlaylistChangeStruct
            if folderPlaylistChangeStruct.folderPlaylist == self.folderPlaylist  {
                loadAndSort (newURLs: folderPlaylistChangeStruct.newURLs)
            }
        }
    }
    
    func getDisplayName (playable: Playable) -> String {
        guard let fileURL = playable.playableItem.url else { return playable.name }
        guard let newURLs else { return playable.name }
        
        let fileName = fileURL.deletingPathExtension ().lastPathComponent

        var prefix = ""
        for newURL in newURLs {
            let newURLName = newURL.deletingPathExtension ().lastPathComponent
            if newURLName == fileName {
                prefix = "**new** "
            }
        }
        return prefix + playable.name
    }
    
    private func loadAndSort (newURLs: [URL]? = nil) {
        let playables = folderPlaylist?.getPlayables () ?? []
        self.newURLs = newURLs
        
        // Sort by name (case-insensitive)
        folderPlayables = playables.sorted { lhs, rhs in
            let lhsName = getDisplayName (playable: lhs)
            let rhsName = getDisplayName (playable: rhs)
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
} // FolderPlaylistView

#Preview {
    Text("FolderPlaylistView Preview")
}
