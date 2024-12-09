//
//  PlayableRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI
import Playlist

struct PlayableRow: View {
    let playablesManager: PlayablesManager
    let listPlayable: ListPlayable
    let showInPlaylist: Bool
    @State var inPlaylist: Bool
    
    init (playablesManager: PlayablesManager, listPlayable: ListPlayable, showInPlaylist: Bool, inPlaylist: Bool) {
        self.playablesManager = playablesManager
        self.listPlayable = listPlayable
        self.showInPlaylist = showInPlaylist
        self.inPlaylist = inPlaylist
    }
    
    private func getFirstLine () -> String {
        return listPlayable.playable.name
    }
    
    private func getSecondLine () -> String {
        let propValue = listPlayable.playable.playableItem.getProperty (property: .Artist)
        if nil != propValue {
            return propValue!
        } else {
            return "none"
        }
    }
    
    private func isSelectedPlaylistReadOnly () -> Bool {
        return playablesManager.basePlaylist.isReadOnly
    }
    
    var body: some View {
        // let _ = Self._printChanges ()
        HStack (spacing: 3) {
            listPlayable.playable.playableItem.getImage ()
                .resizable ()
                .frame (width: 40, height: 40)
                .aspectRatio (contentMode: .fit)
            // Below overlay code extracted from: https://medium.com/@jackvanderpump/how-to-detect-is-an-element-is-visible-in-swiftui-9ff58ca72339
                .overlay (LazyVStack {
                    Color.clear
                        .onAppear {
                            listPlayable.isVisible = true
                        }
                        .onDisappear {
                            listPlayable.isVisible = false
                        }
                })
            VStack (alignment: .leading, spacing: 3) {
                Text (getFirstLine ())
                    .foregroundColor (.primary)
                    .font (.body)
                Text (getSecondLine ())
                    .foregroundColor (.secondary)
                    // .font (.callout)
                    .font (Font.custom ("OpenSans-Bold", size: 15))
            } // VStack
            .id (listPlayable.id)
            Spacer ()
            if showInPlaylist {
                InPlaylistButton (inPlaylist: $inPlaylist)
                    .disabled (isSelectedPlaylistReadOnly ())
                    .onChange (of: inPlaylist) {
                        if isSelectedPlaylistReadOnly () { return }
                        guard let playlist = playablesManager.basePlaylist as? StaticPlaylist else { return }
                        if inPlaylist {
                            playlist.addPlayable (playable: listPlayable.playable)
                        } else {
                            playlist.removePlayable (playable: listPlayable.playable)
                        }
                    }
            }
        } // HStack
    } // Body View
}

#Preview {
    let allPlaylist = getAllPlaylist ()
    let settings = PlaylistSettings ()
    let playablesManager = PlayablesManager (allPlaylist: allPlaylist, basePlaylist: allPlaylist, settings: settings)
    let playable = allPlaylist.getPlayables ()![0]
    let listPlayable = ListPlayable (id: 0, playable: playable, groupByPropertyValue: playable.name)
    PlayableRow (playablesManager: playablesManager, listPlayable: listPlayable, showInPlaylist: true, inPlaylist: false)
}
