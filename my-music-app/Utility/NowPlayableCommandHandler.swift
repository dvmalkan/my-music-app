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
    var playablesManager: PlayablesManager
    
    init (playablesManager: PlayablesManager) {
        self.playablesManager = playablesManager
    }
    
    func setupMediaPlayerNoticationView () {
        let commandCenter = MPRemoteCommandCenter.shared ()
        
        // Add handler for Play Command
        commandCenter.playCommand.addTarget {_ in
            self.playablesManager.play (fromStart: false)
            return .success
        }
        // Add handler for Pause Command
        commandCenter.pauseCommand.addTarget {_ in
            self.playablesManager.pause ()
            return .success
        }
        commandCenter.previousTrackCommand.addTarget {_ in
            self.playablesManager.playPrevious ()
            return .success
        }
        commandCenter.nextTrackCommand.addTarget {_ in
            self.playablesManager.playNext ()
            return .success
        }
        commandCenter.togglePlayPauseCommand.addTarget {_ in
            if self.playablesManager.isPlaying {
                self.playablesManager.pause ()
            } else {
                self.playablesManager.play (fromStart: false)
            }
            return .success
        }
        commandCenter.changeShuffleModeCommand.addTarget { _ in
            var sortOrder = self.playablesManager.sortOrder
            
            if sortOrder == .Shuffle {
                sortOrder = .Ascending
            } else {
                sortOrder = .Shuffle
            }
            self.playablesManager.set (sortOrder: sortOrder, propagateChange: true)
            return .success
        }
        commandCenter.changeRepeatModeCommand.addTarget { _ in
            self.playablesManager.toggleRepeat (propagateChange: true)
            return .success
        }
         
    }
}
