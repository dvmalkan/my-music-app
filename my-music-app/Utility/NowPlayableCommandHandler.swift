//
//  NowPlayableCommand.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/20/24.
//
import Foundation
import MediaPlayer
import Playlist
import MyUtilLib

class NowPlayableCommandHandler {
    private let appContext: AppContext
    private let actionContext: ActionContext
    private let actionManager: ActionManager
    
    public init (appContext: AppContext) {
        self.appContext = appContext
        self.actionContext = appContext.actionContext
        self.actionManager = actionContext.actionManager
        
        self.setupRemoteCommandCenter ()
    }
    
    deinit {
        AppLog.info ("Deinit of NowPlayableHandler called .. a potential problem, except when the App ends")
    }
    
    func setupRemoteCommandCenter () {
        let commandCenter = MPRemoteCommandCenter.shared ()
        
        commandCenter.playCommand.addTarget { [weak self] event in
            if FinishedPlayingNotifier.shared.inPreview { return .commandFailed }
            guard let self = self else { return .commandFailed }
            return self.handlePlayCommand (event)
        }
        commandCenter.pauseCommand.addTarget { [weak self] event in
            if FinishedPlayingNotifier.shared.inPreview { return .commandFailed }
            guard let self = self else { return .commandFailed }
            return self.handlePauseCommand (event)
        }
        commandCenter.previousTrackCommand.addTarget { [weak self] event in
            if FinishedPlayingNotifier.shared.inPreview { return .commandFailed }
            guard let self = self else { return .commandFailed }
            return self.handlePreviousTrackCommand (event)
        }
        
        commandCenter.nextTrackCommand.addTarget { [weak self] event in
            if FinishedPlayingNotifier.shared.inPreview { return .commandFailed }
            guard let self = self else { return .commandFailed }
            return self.handleNextTrackCommand (event)
        }

        commandCenter.togglePlayPauseCommand.addTarget { [weak self] event in
            if FinishedPlayingNotifier.shared.inPreview { return .commandFailed }
            guard let self = self else { return .commandFailed }
            return self.handlePlayPauseCommand (event)
        }
        
        commandCenter.changeRepeatModeCommand.addTarget { [weak self] event in
            if FinishedPlayingNotifier.shared.inPreview { return .commandFailed }
            guard let self = self else { return .commandFailed }
            return handleRepeatModeCommand (event)
        }
        
        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            if FinishedPlayingNotifier.shared.inPreview { return .commandFailed }
            guard let self = self else { return .commandFailed }
            return handlePlaybackPositionCommand (event)
        }

#if os (iOS)
        // Enable receiving remote control events (for CarPlay and Lock Screen)
        UIApplication.shared.beginReceivingRemoteControlEvents ()
#endif
    }
    
    private func handlePlayCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        assert (Thread.isMainThread)
        do {
            let action = PlayPlayableAction (fromStart: false, userInitiated: true)
            try actionManager.perform (action: action, actionContext: actionContext)
            return .success
        } catch {
            AppLog.error ("Now Playing: Play failed. Error: \(error)")
            return .commandFailed
        }
    }
    
    @objc func handlePauseCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        assert (Thread.isMainThread)
        do {
            let action = PausePlayableAction (userInitiated: true)
            try actionManager.perform (action: action, actionContext: actionContext)
            return .success
        } catch {
            AppLog.error ("Now Playing: Pause failed. Error: \(error)")
            return .commandFailed
        }
    }
    
    @objc func handlePreviousTrackCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        assert (Thread.isMainThread)
        do {
            let action = PlayPreviousPlayableAction ()
            try actionManager.perform (action: action, actionContext: actionContext)
            return .success
        } catch {
            AppLog.error ("Now Playing: Play Previous failed. Error: \(error)")
            return .commandFailed
        }
    }
    
    @objc func handleNextTrackCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        assert (Thread.isMainThread)
        do {
            let action = PlayNextPlayableAction ()
            try actionManager.perform (action: action, actionContext: actionContext)
            return .success
        } catch {
            AppLog.error ("Now Playing: Play Next failed. Error: \(error)")
            return .commandFailed
        }
    }
    
    @objc func handlePlayPauseCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        assert (Thread.isMainThread)
        do {
            let action = PlayPausePlayableAction (userInitiated: true)
            try actionManager.perform (action: action, actionContext: actionContext)
            return .success
        } catch {
            AppLog.error ("Now Playing: Play/Pause failed. Error: \(error)")
            return .commandFailed
        }
    }
    
    @objc func handleRepeatModeCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        assert (Thread.isMainThread)
        do {
            let action = ToggleRepeatPlayableAction ()
            try actionManager.perform (action: action, actionContext: actionContext)
            return .success
        } catch {
            AppLog.error ("Now Playing: Toggle Repeat failed. Error: \(error)")
            return .commandFailed
        }
    }
    
    @objc func handlePlaybackPositionCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        assert (Thread.isMainThread)
        do {
            // Get the requested playback position from the event
            guard let playbackPosition = (event as? MPChangePlaybackPositionCommandEvent)?.positionTime else { return .commandFailed }
            
            let action = PlayAtPlayableAction (atTime: playbackPosition)
            try actionManager.perform (action: action, actionContext: actionContext)
            return .success
        } catch {
            AppLog.error ("Now Playing: Play At failed. Error: \(error)")
            return .commandFailed
        }
    }
    
    private func debugEvent (event: MPRemoteCommandEvent) {
        print ("Remote command event:")
        print ("  command:", event.command)
        print ("  timestamp:", event.timestamp)
        print ("  description:", event.description)
    }
}
