//
//  AudioInterruptHandler.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/23/24.
//
import Foundation
import MediaPlayer
import Playlist

class AudioInterruptHandler {
    nonisolated(unsafe) private static var sharedInstance: AudioInterruptHandler?
    
    var playablesManager: PlayablesManager
    
    private init (playablesManager: PlayablesManager) {
        self.playablesManager = playablesManager
        
        let audioSession = AVAudioSession.sharedInstance ()
        NotificationCenter.default.addObserver (self, selector: #selector (audioInterrupt), name: AVAudioSession.interruptionNotification, object: audioSession)
    }
    
    @discardableResult
    public static func sharedInit (playablesManager: PlayablesManager) -> AudioInterruptHandler {
        if sharedInstance == nil {
            sharedInstance = AudioInterruptHandler (playablesManager: playablesManager)
        }
        
        return sharedInstance!
    }

    deinit {
        let audioSession = AVAudioSession.sharedInstance ()
        NotificationCenter.default.removeObserver (self, name: AVAudioSession.interruptionNotification, object: audioSession)
    }
    
    @MainActor @objc func audioInterrupt (notification: NSNotification) {
        if notification.name == AVAudioSession.interruptionNotification {
            if self.playablesManager.playerType != .AVAudioPlayer && self.playablesManager.playerType != .AVPlayer { return }
            guard let info = notification.userInfo else { return }
            
            var intValue: UInt = 0
            (info[AVAudioSessionInterruptionTypeKey] as! NSValue).getValue (&intValue)

            if let type = AVAudioSession.InterruptionType (rawValue: intValue) {
                switch type {
                case .began:
                    print ("Interrupt begin")
                    self.playablesManager.pause ()
                case .ended:
                    print ("Interrupt end")
                    // This does not always work. Returns status 560557684. See link below to understand the error code.
                    // https://learn.microsoft.com/en-us/dotnet/api/avfoundation.avaudiosessionerrorcode?view=xamarin-ios-sdk-12
                    self.playablesManager.play (fromStart: false)
                @unknown default:
                    print ("Unhandled interruption \(type)")
                }
            }
        }
    }
}
