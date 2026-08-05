//
//  AppContext.swift
//  my-music-app
//
//  Created by Deepak Malkan on 8/3/26.
//

import Playlist

@available(iOS 17.0, *)
@available(macOS 12.0, *)
public struct AppContext {

    let playlistManager: PlaylistManager
    let playablesManager: PlayablesManager
    let playlistSettings: PlaylistSettings
    let playlistDb: PlaylistDb
    let nowPlayableCommandHandler: NowPlayableCommandHandler
#if os (iOS)
    let audioInterruptHandler: AudioInterruptHandler
#endif
}
