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
    private let appContext: AppContext
    private let actionContext: ActionContext
    private let actionManager: ActionManager
    private var listening: Bool = false
    
    public init (appContext: AppContext) {
        self.appContext = appContext
        self.actionContext = appContext.actionContext
        self.actionManager = actionContext.actionManager
        
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleAVAudioPlayer), name: .avAudioPlayer, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleAVAudioEnginePlayer), name: .avAudioEnginePlayer, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleAVPlayer), name: .avPlayer, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleMPMusicPlayer), name: .mpMusicPlayer, object: nil)
    }
    
    deinit {
        stopListeningToInterrupts ()
        NotificationCenter.default.removeObserver (self, name: .avAudioPlayer, object: nil)
        NotificationCenter.default.removeObserver (self, name: .avAudioEnginePlayer, object: nil)
        NotificationCenter.default.removeObserver (self, name: .avPlayer, object: nil)
        NotificationCenter.default.removeObserver (self, name: .mpMusicPlayer, object: nil)
    }
    
    private func listenToAudioInterrupts () {
        if !listening {
            AppLog.info ("Listening to audio interrupts")
            let audioSession = AVAudioSession.sharedInstance ()
            NotificationCenter.default.addObserver (self, selector: #selector (handleAudioInterrupt), name: AVAudioSession.interruptionNotification, object: audioSession)
            NotificationCenter.default.addObserver (self, selector: #selector(handleAudioRouteChange), name: AVAudioSession.routeChangeNotification, object: audioSession)
            listening = true
        }
    }
    
    private func stopListeningToInterrupts () {
        if listening {
            AppLog.info ("Stop listening to interrupts")
            NotificationCenter.default.removeObserver (self, name: AVAudioSession.interruptionNotification, object: nil)
            NotificationCenter.default.removeObserver (self, name: AVAudioSession.routeChangeNotification, object: nil)
            listening = false
        }
        
    }
    
    @objc private func handleAVAudioPlayer (notification: NSNotification) {
        listenToAudioInterrupts ()
    }

    @objc private func handleAVAudioEnginePlayer (notification: NSNotification) {
        listenToAudioInterrupts ()
    }

    @objc private func handleAVPlayer (notification: NSNotification) {
        listenToAudioInterrupts ()
    }

    // When a MPMusicPlayerController is in play, we don't need to listen to interrupts.
    // The Controller manages the audio interrupts.
    // TBD: To determine if the Controller also manages route change interrupts
    @objc private func handleMPMusicPlayer (notification: NSNotification) {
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
                    do {
                        let action = PausePlayableAction (userInitiated: false)
                        try actionManager.perform (action: action, actionContext: actionContext)
                    } catch {
                        AppLog.error ("Interrupt begin: pause failed. Error: \(error)")
                    }
                case .ended:
                    AppLog.info ("Interrupt end")
                    // This does not always work. Returns status 560557684. See link below to understand the error code.
                    // https://learn.microsoft.com/en-us/dotnet/api/avfoundation.avaudiosessionerrorcode?view=xamarin-ios-sdk-12
                    do {
                        let action = PlayPlayableAction (fromStart: false,userInitiated: false)
                        try actionManager.perform (action: action, actionContext: actionContext)
                    } catch {
                        AppLog.error ("Interrupt begin: play failed. Error: \(error)")
                    }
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
            do {
                let action = PausePlayableAction (userInitiated: false)
                try actionManager.perform (action: action, actionContext: actionContext)
            } catch {
                AppLog.error ("Route change - newDevice: pause failed. Error: \(error)")
            }

        // The old device became unavailable (e.g. headphones have been unplugged).
        case .oldDeviceUnavailable:
            AppLog.info ("AirPlay: Old Device Unavailable")
            // A pause call is not absolutely necessary, since the interrupt handler above also pauses the playablesManager.
            // But we call pause regardless, just for safety.
            do {
                let action = PausePlayableAction (userInitiated: false)
                try actionManager.perform (action: action, actionContext: actionContext)
            } catch {
                AppLog.error ("Route change - oldDevice: pause failed. Error: \(error)")
            }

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
