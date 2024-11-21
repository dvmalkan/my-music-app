//
//  NowPlayableCommand.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/20/24.
//
import Foundation
import MediaPlayer

class NowPlayableCommandHandler {
    var playablesView: PlayablesView?
    
    init(playablesView: PlayablesView? = nil) {
        self.playablesView = playablesView
    }
    
    func setupMediaPlayerNoticationView () {
        let commandCenter = MPRemoteCommandCenter.shared ()
        
        // Add handler for Play Command
        commandCenter.playCommand.addTarget {_ in
            guard let playablesView = self.playablesView else { return .success }
            playablesView.playSelection (fromStart: false)
            return .success
        }
        // Add handler for Pause Command
        commandCenter.pauseCommand.addTarget {_ in
            guard let playablesView = self.playablesView else { return .success }
            playablesView.pauseSelection ()
            return .success
        }
        commandCenter.previousTrackCommand.addTarget {_ in
            guard let playablesView = self.playablesView else { return .success }
            playablesView.playPrevious ()
            return .success
        }
        commandCenter.nextTrackCommand.addTarget {_ in
            guard let playablesView = self.playablesView else { return .success }
            playablesView.playNext ()
            return .success
        }
    }
}

/*
class NowPlayableCommand: CaseIterable {
    
    case play, pause, togglePlayPause,
         nextTrack, previousTrack,
         changePlaybackRate, changePlaybackPosition,
         skipForward, skipBackward,
         seekForward, seekBackward
}

// MARK:- MPRemoteCommand

extension NowPlayableCommand {
  var remoteCommand: MPRemoteCommand {
        
        let commandCenter = MPRemoteCommandCenter.shared ()
        
        switch self {
        case .play:
            return commandCenter.playCommand
        case .pause:
            return commandCenter.pauseCommand
        case .togglePlayPause:
            return commandCenter.togglePlayPauseCommand
        case .nextTrack:
            return commandCenter.nextTrackCommand
        case .previousTrack:
            return commandCenter.previousTrackCommand
        case .changePlaybackRate:
            return commandCenter.changePlaybackRateCommand
        case .changePlaybackPosition:
            return commandCenter.changePlaybackPositionCommand
        case .skipForward:
            return commandCenter.skipForwardCommand
        case .skipBackward:
            return commandCenter.skipBackwardCommand
    
        case .seekForward:
            return commandCenter.seekForwardCommand
        case .seekBackward:
            return commandCenter.seekBackwardCommand
        }
    }
    
    // Adding Handler and accepting an escaping closure for event handling for a particular remote command
    func addHandler (remoteCommandHandler: @escaping  (NowPlayableCommand, MPRemoteCommandEvent) -> (MPRemoteCommandHandlerStatus)) {
        let commandCenter = MPRemoteCommandCenter.shared ()
        
        switch self {
        case .skipBackward:
            commandCenter.skipBackwardCommand.preferredIntervals = [10.0]
        case .skipForward:
            commandCenter.skipForwardCommand.preferredIntervals = [10.0]
        default:
            break
        }
        
        self.remoteCommand.addTarget { event in
            remoteCommandHandler(self,event)
        }
    }
}

/*
 protocol NowPlayable {
 var supportedNowPlayableCommands: [NowPlayableCommand] { get }
 
 func configureRemoteCommands(remoteCommandHandler: @escaping  (NowPlayableCommand, MPRemoteCommandEvent)->(MPRemoteCommandHandlerStatus))
 func handleRemoteCommand(for type: NowPlayableCommand, with event: MPRemoteCommandEvent)-> MPRemoteCommandHandlerStatus
 
 func handleInterruption(for type: NowPlayableInterruption)
 
 func handleNowPlayingItemChange()
 func handleNowPlayingItemPlaybackChange()
 
 func addNowPlayingObservers()
 
 func setNowPlayingInfo(with metadata: NowPlayableStaticMetadata)
 func setNowPlayingPlaybackInfo(with metadata: NowPlayableDynamicMetaData)
 
 func resetNowPlaying()
 }
 */

*/
