//
//  MusicFileRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI
import Playlist

struct PlayableRow: View {
    @State var playablesManager: PlayablesManager
    var playable: Playable
    var groupBy: GroupBy
    var showInPlaylist: Bool
    @State var inPlaylist: Bool
    
    init (playablesManager: PlayablesManager, playable: Playable, groupBy: GroupBy, showInPlaylist: Bool, inPlaylist: Bool) {
        self.playablesManager = playablesManager
        self.playable = playable
        self.groupBy = groupBy
        self.showInPlaylist = showInPlaylist
        self.inPlaylist = inPlaylist
    }
    
    private func getFirstLine () -> String {
        return playable.name
    }
    
    private func getSecondLine () -> String {
        var property = groupBy.getPlayableProperty ()
        if property == .Name { property = .Artist }
        
        let propValue = playable.playableItem.getProperty (property: property)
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
            playable.playableItem.getImage ()
                .resizable ()
                .frame (width: 40, height: 40)
                .aspectRatio(contentMode: .fit)
                // Below overlay code extracted from: https://medium.com/@jackvanderpump/how-to-detect-is-an-element-is-visible-in-swiftui-9ff58ca72339
                .overlay (LazyVStack {
                    Color.clear
                    .onAppear {
                        playable.isVisible = true
                    }
                    .onDisappear {
                        playable.isVisible = false
                    }
                })
            VStack (alignment: .leading, spacing: 3) {
                Text (getFirstLine ())
                    .foregroundColor (.primary)
                    .font (.body)
                Text (getSecondLine ())
                    .foregroundColor (.secondary)
                    // .font(.callout)
                    .font (Font.custom ("OpenSans-Bold", size: 15))
            } // VStack
            Spacer ()
            if showInPlaylist {
                InPlaylistButton (inPlaylist: $inPlaylist)
                    .disabled (isSelectedPlaylistReadOnly ())
                    .onChange (of: inPlaylist) {
                        if isSelectedPlaylistReadOnly () { return }
                        guard let playlist = playablesManager.basePlaylist as? StaticPlaylist else { return }
                        if inPlaylist {
                            playlist.addPlayable (playable: playable)
                        } else {
                            playlist.removePlayable (playable: playable)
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
    let playable = allPlaylist.getPlayables()![0]
    PlayableRow (playablesManager: playablesManager, playable: playable, groupBy: GroupBy.Name, showInPlaylist: true, inPlaylist: false)
}
