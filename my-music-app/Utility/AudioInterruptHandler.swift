//
//  AudioInterruptHandler.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/23/24.
//

#if os(iOS)
import Foundation
import MediaPlayer
import Playlist
import MyUtilLib

class AudioInterruptHandler {
    nonisolated(unsafe) private static var sharedInstance: AudioInterruptHandler?
    
    private let playablesManager: PlayablesManager
    private let settings: PlaylistSettings
    private var listening: Bool = false
    
    private init (playablesManager: PlayablesManager, settings: PlaylistSettings) {
        self.playablesManager = playablesManager
        self.settings = settings
        
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleAVAudioPlayer), name: .avAudioPlayer, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleAVAudioEnginePlayer), name: .avAudioEnginePlayer, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleAVPlayer), name: .avPlayer, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleMediaPlayer), name: .mediaPlayer, object: nil)
    }
    
    deinit {
        stopListeningToInterrupts ()
        NotificationCenter.default.removeObserver (self, name: .avAudioPlayer, object: nil)
        NotificationCenter.default.removeObserver (self, name: .avAudioEnginePlayer, object: nil)
        NotificationCenter.default.removeObserver (self, name: .avPlayer, object: nil)
        NotificationCenter.default.removeObserver (self, name: .mediaPlayer, object: nil)
    }
    
    @discardableResult
    public static func sharedInit (playablesManager: PlayablesManager, settings: PlaylistSettings) -> AudioInterruptHandler {
        if sharedInstance == nil {
            sharedInstance = AudioInterruptHandler (playablesManager: playablesManager, settings: settings)
        }
        
        return sharedInstance!
    }

    private func listenToInterrupts () {
        if !listening {
            settings.logInfo ("Listening to interrupts")
            let audioSession = AVAudioSession.sharedInstance ()
            NotificationCenter.default.addObserver (self, selector: #selector (audioInterrupt), name: AVAudioSession.interruptionNotification, object: audioSession)
            listening = true
        }
    }
    
    private func stopListeningToInterrupts () {
        if listening {
            settings.logInfo ("Stop listening to interrupts")
            NotificationCenter.default.removeObserver (self, name: AVAudioSession.interruptionNotification, object: nil)
            listening = false
        }
        
    }
    
    @objc private func handleAVAudioPlayer (notification: NSNotification) {
        listenToInterrupts ()
    }

    @objc private func handleAVAudioEnginePlayer (notification: NSNotification) {
        listenToInterrupts ()
    }

    @objc private func handleAVPlayer (notification: NSNotification) {
        listenToInterrupts ()
    }

    @objc private func handleMediaPlayer (notification: NSNotification) {
        stopListeningToInterrupts ()
    }

    @MainActor @objc func audioInterrupt (notification: NSNotification) {
        if notification.name == AVAudioSession.interruptionNotification {
            guard let info = notification.userInfo else { return }
            
            var intValue: UInt = 0
            (info[AVAudioSessionInterruptionTypeKey] as! NSValue).getValue (&intValue)

            if let type = AVAudioSession.InterruptionType (rawValue: intValue) {
                switch type {
                case .began:
                    settings.logInfo ("Interrupt begin")
                    self.playablesManager.pause (userInitiated: false)
                case .ended:
                    settings.logInfo ("Interrupt end")
                    // This does not always work. Returns status 560557684. See link below to understand the error code.
                    // https://learn.microsoft.com/en-us/dotnet/api/avfoundation.avaudiosessionerrorcode?view=xamarin-ios-sdk-12
                    self.playablesManager.play (fromStart: false, userInitiated: false)
                @unknown default:
                    settings.logInfo ("Unhandled interruption \(type)")
                }
            }
        }
    }
}

#endif
