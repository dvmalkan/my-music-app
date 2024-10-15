//
//  MusicFileRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import SwiftUI
import Playlist

struct PlayableRow: View {
    var playablesProvider: PlayablesProvider
    var playable: Playable
    var organizeBy: String
    var showInPlaylist: Bool
    @State var inPlaylist: Bool
    
    private func getFirstLine () -> String {
        return playable.name
    }
    
    private func getSecondLine () -> String {
        return (playable.playableItem.getProperty (
            property: getOrganizeByProperty (organizeBy: organizeBy)) ?? "")
    }
    
    private func isSelectedPlaylistReadOnly () -> Bool {
        return playablesProvider.selectedPlaylist.isReadOnly
    }
    
    var body: some View {
        HStack (spacing: 3) {
            playable.playableItem.getImage ()
                .resizable ()
                .frame (width: 40, height: 40)
                .aspectRatio(contentMode: .fit)
            VStack (alignment: .leading, spacing: 3) {
                Text (getFirstLine ())
                    .foregroundColor (.primary)
                    .font (.body)
                Text (getSecondLine ())
                    .foregroundColor (.secondary)
                    // .font(.callout)
                    .font (Font.custom ("OpenSans-Bold", size: 12.3))
            }
            Spacer ()
            if showInPlaylist {
                InPlaylistButton (inPlaylist: $inPlaylist)
                    .disabled (isSelectedPlaylistReadOnly ())
                    .onChange (of: inPlaylist) {
                        if isSelectedPlaylistReadOnly () { return }
                        guard let playlist = playablesProvider.selectedPlaylist as? StaticPlaylist else { return }
                        if inPlaylist {
                            print ("Add Playable")
                            playlist.addPlayable (playable: playable)
                        } else {
                            print ("Remove Playable")
                            playlist.removePlayable (playable: playable)
                        }
                    }
            }
        }
    }
}

#Preview {
    let allPlaylist = getAllPlaylist ()
    let playablesProvider = PlayablesProvider (allPlaylist: allPlaylist, selectedPlaylist: allPlaylist)
    let playable = allPlaylist.getPlayables()![0]
    PlayableRow (playablesProvider: playablesProvider, playable: playable, organizeBy: "Song", showInPlaylist: true, inPlaylist: false)
}
