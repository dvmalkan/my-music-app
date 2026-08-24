//
//  AppContext.swift
//  my-music-app
//
//  Created by Deepak Malkan on 8/3/26.
//

import Playlist

@available(iOS 16.0, *)
@available(macOS 13.0, *)
public struct AppContext {

    public let actionManager: ActionManager
    public let playlistManager: PlaylistManager
    public let playablesManager: PlayablesManager
    public let playlistSettings: PlaylistSettings
    public let regularAudioEngineManager: AVAudioEngineManager
    public let previewAudioEngineManager: AVAudioEngineManager
    public let playlistDb: PlaylistDb
    let nowPlayableCommandHandler: NowPlayableCommandHandler    // Not public - cannot be accessed outside the main-app's module
#if os (iOS)
    let audioInterruptHandler: AudioInterruptHandler            // Not public - cannot be accessed outside the main-app's module
#endif
    
    public var actionContext: ActionContext {
        get { ActionContext (
                actionManager: actionManager,
                playlistManager: playlistManager,
                playablesManager: playablesManager,
                playlistSettings: playlistSettings,
                regularAudioEngineManager: regularAudioEngineManager,
                previewAudioEngineManager: previewAudioEngineManager
        ) }
    }
}
