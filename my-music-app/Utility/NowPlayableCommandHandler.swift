//
//  NowPlayableCommand.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/20/24.
//
import Foundation
import MediaPlayer
import Playlist

class NowPlayableCommandHandler {
    nonisolated(unsafe) private static var sharedInstance: NowPlayableCommandHandler?
    
    var playablesManager: PlayablesManager
    
    private init (playablesManager: PlayablesManager) {
        self.playablesManager = playablesManager
    }
    
    @discardableResult
    public static func sharedInit (playablesManager: PlayablesManager) -> NowPlayableCommandHandler {
        if sharedInstance == nil {
            sharedInstance = NowPlayableCommandHandler (playablesManager: playablesManager)
        }
        
        return sharedInstance!
    }

    func setupMediaPlayerNoticationView () {
        let commandCenter = MPRemoteCommandCenter.shared ()
        
        commandCenter.playCommand.addTarget { [unowned self] event in
            return handlePlayCommand (event)
        }
        commandCenter.pauseCommand.addTarget { [unowned self] event in
            return handlePauseCommand (event)
        }
        commandCenter.previousTrackCommand.addTarget { [unowned self] event in
            return handlePreviousTrackCommand (event)
        }
        
        commandCenter.nextTrackCommand.addTarget { [unowned self] event in
            return handleNextTrackCommand (event)
        }
        
        commandCenter.togglePlayPauseCommand.addTarget { [unowned self] event in
            return handlePlayPauseCommand (event)
        }
        
        commandCenter.changeShuffleModeCommand.currentShuffleType = MPShuffleType.items
        commandCenter.changeShuffleModeCommand.addTarget { [unowned self] event in
            return handleShuffleModeCommand (event)
        }
        
        commandCenter.changeRepeatModeCommand.addTarget { [unowned self] event in
            return handleRepeatModeCommand (event)
        }
        
        commandCenter.changePlaybackPositionCommand.addTarget { [unowned self] event in
            return handlePlaybackPositionCommand (event)
        }

#if os (iOS)
        // Enable receiving remote control events (for CarPlay and Lock Screen)
        UIApplication.shared.beginReceivingRemoteControlEvents()
#endif
    }
    
    @MainActor private func handlePlayCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        self.playablesManager.play (fromStart: false)
        self.playablesManager.updateNowPlayingInfo ()
        return .success
    }
    
    @MainActor @objc func handlePauseCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        self.playablesManager.pause ()
        self.playablesManager.updateNowPlayingInfo ()
        return .success
    }
    
    @MainActor @objc func handlePreviousTrackCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        self.playablesManager.playPrevious ()
        return .success
    }
    
    @MainActor @objc func handleNextTrackCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        self.playablesManager.playNext ()
        return .success
    }
    
    @MainActor @objc func handlePlayPauseCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        if self.playablesManager.isPlaying {
            self.playablesManager.pause ()
        } else {
            self.playablesManager.play (fromStart: false)
        }
        self.playablesManager.updateNowPlayingInfo ()
        return .success
    }
    
    @objc func handleShuffleModeCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        var sortOrder = self.playablesManager.sortOrder
        
        if sortOrder == .Shuffle {
            sortOrder = .Ascending
        } else {
            sortOrder = .Shuffle
        }
        self.playablesManager.set (sortOrder: sortOrder, propagateChange: true)
        return .success
    }
    
    @objc func handleRepeatModeCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        self.playablesManager.toggleRepeat (propagateChange: true)
        return .success
    }
    
    @objc func handlePlaybackPositionCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        // Get the requested playback position from the event
        if let playbackPosition = (event as? MPChangePlaybackPositionCommandEvent)?.positionTime {
            self.playablesManager.playAt (atTime: playbackPosition)
            return .success
        }
        return .commandFailed
    }
}
