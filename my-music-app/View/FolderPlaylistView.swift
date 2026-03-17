import SwiftUI
import Playlist

struct FolderPlaylistView: View {
    let folderPlaylist: FolderPlaylist?
    @State private var items: [Playable] = []
    @State public var selectedPlayable: Playable?

    var body: some View {
        List (selection: $selectedPlayable) {
            ForEach (items, id: \.self) { playable in
                HStack {
                    Text (playable.name)
                        .lineLimit(1)
                    Spacer ()
                }
            }
            .onDelete (perform: delete)
        }
        .navigationTitle (folderPlaylist?.name ?? "No Shared Songs")
        .toolbar { EditButton () }
        .onAppear { loadAndSort () }
    }
    
    private func loadAndSort () {
        let playables = folderPlaylist?.getPlayables () ?? []
        
        // Sort by name (case-insensitive)
        items = playables.sorted { lhs, rhs in
            lhs.name.localizedCaseInsensitiveCompare (rhs.name) == .orderedAscending
        }
    }

    private func delete (at offsets: IndexSet) {
        guard let folderPlaylist else { return }
        var deletedOffsets = IndexSet ()
        for index in offsets {
            let playable = items[index]
            if folderPlaylist.delete (playable: playable) {
                deletedOffsets.insert (index)
            }
        }
        items.remove (atOffsets: deletedOffsets)
    }
} // FolderPlaylistView

#Preview {
    Text("FolderPlaylistView Preview")
}
