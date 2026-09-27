//
//  AppContext.swift
//  my-music-app
//
//  Created by Deepak Malkan on 8/3/26.
//

import Playlist
import Foundation

@available(iOS 16.0, *)
@available(macOS 13.0, *)
public struct AppContext {

    let applicationName: String
    let subscriptionManager: SubscriptionManager
    let actionManager: ActionManager
    let playlistManager: PlaylistManager
    let playablesManager: PlayablesManager
    let playlistSettings: PlaylistSettings
    let regularAudioEngineManager: AVAudioEngineManager
    let previewAudioEngineManager: AVAudioEngineManager
    let playlistDb: PlaylistDb
    
    init (
        subscriptionManager: SubscriptionManager,
        actionManager: ActionManager,
        playlistManager: PlaylistManager,
        playablesManager: PlayablesManager,
        playlistSettings: PlaylistSettings,
        regularAudioEngineManager: AVAudioEngineManager,
        previewAudioEngineManager: AVAudioEngineManager,
        playlistDb: PlaylistDb)
    {
        self.applicationName = Bundle.main.applicationName
        self.subscriptionManager = subscriptionManager
        self.actionManager = actionManager
        self.playlistManager = playlistManager
        self.playablesManager = playablesManager
        self.playlistSettings = playlistSettings
        self.regularAudioEngineManager = regularAudioEngineManager
        self.previewAudioEngineManager = previewAudioEngineManager
        self.playlistDb = playlistDb
    }
    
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

extension Bundle {
    var applicationName: String {
        object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? ""
    }
}
