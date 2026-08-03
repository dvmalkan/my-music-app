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
    nonisolated(unsafe) private static var sharedInstance: NowPlayableCommandHandler?
    
    var playablesManager: PlayablesManager
    
    private init (playablesManager: PlayablesManager) {
        self.playablesManager = playablesManager
    }
    
    deinit {
        AppLog.info ("Deinit of NowPlayableHandler called .. a potential problem, except when the App ends")
    }
    
    @discardableResult
    public static func sharedInit (playablesManager: PlayablesManager) -> NowPlayableCommandHandler {
        if sharedInstance == nil {
            sharedInstance = NowPlayableCommandHandler (playablesManager: playablesManager)
        }
        
        return sharedInstance!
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
        
        commandCenter.changeShuffleModeCommand.currentShuffleType = MPShuffleType.items
        commandCenter.changeShuffleModeCommand.addTarget { [weak self] event in
            if FinishedPlayingNotifier.shared.inPreview { return .commandFailed }
            guard let self = self else { return .commandFailed }
            return self.handleShuffleModeCommand (event)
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
        DispatchQueue.main.async {
        self.playablesManager.play (fromStart: false)
        }
        return .success
    }
    
    @objc func handlePauseCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        DispatchQueue.main.async {
            self.playablesManager.pause ()
        }
        return .success
    }
    
    @objc func handlePreviousTrackCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        DispatchQueue.main.async {
            self.playablesManager.playPrevious ()
        }
        return .success
    }
    
    @objc func handleNextTrackCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        DispatchQueue.main.async {
            self.playablesManager.playNext ()
        }
        return .success
    }
    
    @objc func handlePlayPauseCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        DispatchQueue.main.async {
            if self.playablesManager.isPlaying {
                self.playablesManager.pause ()
            } else {
                self.playablesManager.play (fromStart: false)
            }
        }
        return .success
    }
    
    @objc func handleShuffleModeCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        DispatchQueue.main.async {
            var sortOrder = self.playablesManager.sortOrder
            
            if sortOrder == .Shuffle {
                sortOrder = .Recommended
            } else {
                sortOrder = .Shuffle
            }
            self.playablesManager.set (sortOrder: sortOrder, propagateChange: true)
        }
        return .success
    }
    
    @objc func handleRepeatModeCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        DispatchQueue.main.async {
            self.playablesManager.toggleRepeat (propagateChange: true)
        }
        return .success
    }
    
    @objc func handlePlaybackPositionCommand (_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        // Get the requested playback position from the event
        guard let playbackPosition = (event as? MPChangePlaybackPositionCommandEvent)?.positionTime else { return .commandFailed }
        
        DispatchQueue.main.async {
            self.playablesManager.playAt (atTime: playbackPosition)
        }
        return .success
    }
}
