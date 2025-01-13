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

class AudioInterruptHandler {
    nonisolated(unsafe) private static var sharedInstance: AudioInterruptHandler?
    
    var playablesManager: PlayablesManager
    var listening: Bool = false
    
    private init (playablesManager: PlayablesManager) {
        self.playablesManager = playablesManager
        
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleAVAudioPlayer), name: .avAudioPlayer, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleAVPlayer), name: .avPlayer, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleMediaPlayer), name: .mediaPlayer, object: nil)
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
        stopListeningToInterrupts ()
    }
    
    private func listenToInterrupts () {
        if !listening {
            print ("Listening to interrupts")
            let audioSession = AVAudioSession.sharedInstance ()
            NotificationCenter.default.addObserver (self, selector: #selector (audioInterrupt), name: AVAudioSession.interruptionNotification, object: audioSession)
            listening = true
        }
    }
    
    private func stopListeningToInterrupts () {
        if listening {
            print ("Stop listening to interrupts")
            NotificationCenter.default.removeObserver (self, name: AVAudioSession.interruptionNotification, object: nil)
            listening = false
        }
        
    }
    
    @objc private func handleAVAudioPlayer (notification: NSNotification) {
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

#endif
