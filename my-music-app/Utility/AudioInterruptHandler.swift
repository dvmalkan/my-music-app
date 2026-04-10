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
            AppLog.info ("Listening to interrupts")
            let audioSession = AVAudioSession.sharedInstance ()
            NotificationCenter.default.addObserver (self, selector: #selector (handleAudioInterrupt), name: AVAudioSession.interruptionNotification, object: audioSession)
            NotificationCenter.default.addObserver (self, selector: #selector(handleAudioRouteChange), name: AVAudioSession.routeChangeNotification, object: AVAudioSession.sharedInstance()
            )
            listening = true
        }
    }
    
    private func stopListeningToInterrupts () {
        if listening {
            AppLog.info ("Stop listening to interrupts")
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

    @objc private func handleAudioInterrupt (notification: NSNotification) {
        if notification.name == AVAudioSession.interruptionNotification {
            guard let info = notification.userInfo else { return }
            
            var intValue: UInt = 0
            (info[AVAudioSessionInterruptionTypeKey] as! NSValue).getValue (&intValue)

            if let type = AVAudioSession.InterruptionType (rawValue: intValue) {
                switch type {
                case .began:
                    AppLog.info ("Interrupt begin")
                    self.playablesManager.pause (userInitiated: false)
                case .ended:
                    AppLog.info ("Interrupt end")
                    // This does not always work. Returns status 560557684. See link below to understand the error code.
                    // https://learn.microsoft.com/en-us/dotnet/api/avfoundation.avaudiosessionerrorcode?view=xamarin-ios-sdk-12
                    self.playablesManager.play (fromStart: false, userInitiated: false)
                @unknown default:
                    AppLog.info ("Unhandled interruption \(type)")
                }
            }
        }
    }
    
    @objc private func handleAudioRouteChange (notification: Notification) {

        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason (rawValue: reasonValue)
        else { return }

        switch reason {

        // A new device became available (e.g. headphones have been plugged in) .
        case .newDeviceAvailable:
            AppLog.info ("AirPlay: New Device Available")
            // If a newDevice is made available, then we pause the current playing, since NowPlaying goes into pause mode.
            self.playablesManager.pause (userInitiated: false)

        // The old device became unavailable (e.g. headphones have been unplugged).
        case .oldDeviceUnavailable:
            AppLog.info ("AirPlay: Old Device Unavailable")
            // A pause call is not absolutely necessary, since the interrupt handler above also pauses the playablesManager.
            // But we call pause regardless, just for safety.
            self.playablesManager.pause (userInitiated: false)

        // The route has been overridden (e.g. category is AVAudioSessionCategoryPlayAndRecord and
        // the output has been changed from the receiver, which is the default, to the speaker).
        case .override:
            AppLog.info ("AirPlay: Route Override")
            // Not sure what to do here.

        // Indicates that the set of input and/our output ports has not changed, but some aspect of
        // their configuration has changed.  For example, a port's selected data source has changed.
        // (Introduced in iOS 7.0, watchOS 2.0, tvOS 9.0).
        case .routeConfigurationChange:
            AppLog.info ("AirPlay: Route configuration change")
            // Not sure what to do here.
            
        // The audio category has changed (e.g. AVAudioSessionCategoryPlayback has been changed to
        // AVAudioSessionCategoryPlayAndRecord).
        case .categoryChange:
            AppLog.info ("AirPlay: Category change")
            // Not sure what to do here.

        default:
            break
        }
    }
}

#endif
