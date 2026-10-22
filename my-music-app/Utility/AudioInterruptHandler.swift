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

private func play (actionContext: ActionContext, delay: Bool = false) {
    if delay {
        // Introduce a slight delay to let the rest of the system catchup. The 0.1 sec is simply a guess.
        Thread.sleep (forTimeInterval: 0.1)
    }
    
    do {
        let action = PlayPlayableAction (fromStart: false, userInitiated: false)
        try actionContext.actionManager.perform (action: action, actionContext: actionContext)
    } catch {
        AppLog.error ("Audio Interrupt end: play failed. Error: \(error)")
    }
}
    
private func playDispatch (actionContext: ActionContext, delay: Bool = false) {
    if Thread.isMainThread {
        play (actionContext: actionContext, delay: delay)
    } else {
        Task { @MainActor in
            play (actionContext: actionContext, delay: delay)
        }
    }
}

private func pause (actionContext: ActionContext) {
    do {
        let action = PausePlayableAction (userInitiated: false)
        try actionContext.actionManager.perform (action: action, actionContext: actionContext)
    } catch {
        AppLog.error ("Audio Interrupt begin: pause failed. Error: \(error)")
    }
}

private func pauseDispatch (actionContext: ActionContext) {
    if Thread.isMainThread {
        pause (actionContext: actionContext)
    } else {
        Task { @MainActor in
            pause (actionContext: actionContext)
        }
    }
}

class AudioInterruptHandler {
    private let appContext: AppContext
    private let actionContext: ActionContext
    private let audioInterruptPoll: AudioInterruptPoll
    private var listening: Bool = false
    private var delayBeforeNextPlay = false
    
    public init (appContext: AppContext) {
        self.appContext = appContext
        self.actionContext = appContext.actionContext
        self.audioInterruptPoll = AudioInterruptPoll (actionContext: actionContext)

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
            let audioSession = AVAudioSession.sharedInstance ()
            NotificationCenter.default.removeObserver (self, name: AVAudioSession.interruptionNotification, object: audioSession)
            NotificationCenter.default.removeObserver (self, name: AVAudioSession.routeChangeNotification, object: audioSession)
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
            guard let info = notification.userInfo,
                  let typeValue = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType (rawValue: typeValue)
                else {
                    AppLog.error ("Invalid audio interruption notification")
                    return
                }

                switch type {
                case .began:
                    AppLog.info ("Interrupt begin")
                    pauseDispatch (actionContext: actionContext)
                    audioInterruptPoll.start ()
                case .ended:
                    let optionsValue = info[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                    let options = AVAudioSession.InterruptionOptions (rawValue: optionsValue)
                    
                    audioInterruptPoll.stop ()

                    guard options.contains (.shouldResume) else {
                        AppLog.info ("Interrupt ended; automatic resume not recommended")
                        return
                    }

                    AppLog.info ("Interrupt ended; resuming playback")
                    playDispatch (actionContext: self.actionContext, delay: delayBeforeNextPlay)
                    delayBeforeNextPlay = false
                    
                @unknown default:
                    AppLog.info ("Unhandled interruption \(type)")
                }
        }
    } // end handleAudioInterrupt
    
    @objc private func handleAudioRouteChange (notification: Notification) {

        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason (rawValue: reasonValue)
        else {
            AppLog.error ("Invalid audio route change notification")
            return
        }

        switch reason {

        // A new device became available (e.g. headphones have been plugged in) .
        case .newDeviceAvailable:
            AppLog.info ("AirPlay: New Device Available")
            // If a newDevice is made available, then we pause the current playing, since NowPlaying goes into pause mode.
            pauseDispatch (actionContext: actionContext)

        // The old device became unavailable (e.g. headphones have been unplugged).
        case .oldDeviceUnavailable:
            AppLog.info ("AirPlay: Old Device Unavailable")
            // A pause call is not absolutely necessary, since the interrupt handler above also pauses the playablesManager.
            /*
            // Or we could call pause regardless, if required just for safety.
             pauseDispatch (actionContext: actionContext)
             */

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
            // This seems to occur when the audio temporarily switches to the phone device from
            // say an external bluetooth device, such as when Siri is invoked or a phone call comes in.
            // The audio route change notification is sent when the audio route changes back to the external device.
            // The Siri call, pauses the play. Later, when Siri is done the audio route switches back to the external
            // device, and the audio route change notification is sent again.
            // Also the interrupt handler is invoked when the Siri call is done, and the play resumes.
            // The issue is that it takes some time for the audio route to switch back to the external device, and
            // the interrupt handler is invoked before the audio route switches successfully. As a result the subsequent
            // play command fails, since the audio route is not ready yet. The workaround solution is to delay the
            // play command.
            AppLog.info ("AirPlay: Category change")
            self.delayBeforeNextPlay = true
            /*
            let session = AVAudioSession.sharedInstance ()
            let previousRoute = userInfo[AVAudioSessionRouteChangePreviousRouteKey] as? AVAudioSessionRouteDescription

            AppLog.info ("""
                    Audio category change
                    Previous route: \(String(describing: previousRoute))
                    Current route: \(session.currentRoute)
                    Current category: \(session.category)
                    """)
             */

        default:
            break
        }
    }
} // AudioInterruptHandler

// MARK: - Audio interruption polling
// The Audio poller is required in the case when Siri is invoked, and the audio route changes to the phone device.
// When Siri is done, the audio route changes back to the external device, and the audio interruption ends.
// However, it takes some time for the audio route to switch back to the external device, as Siri hovers around after
// executing a command, waiting for another command. Sometimes, Siri hovers around for almost 10 seconds, before it finally
// goes away. During this time, the app remains in pause mode, which is too large a pause.
// The poller is used to check if the Siri has finished executing the command, to allow play to proceed.
//
// The check to determine if Siri has finished executing the command is not documented. The poller decides
// on the basis of the secondaryAudioShouldBeSilencedHint property of the AVAudioSession.
// When this property becomes false, it is assumed that Siri has finished executing the command, and the play can proceed.
// This is heuristic is highly iffy, it seems to work only when the audio is not piped thru Bluetooth.
// In this case, secondaryAudioShouldBeSilencedHint remains true.
public class AudioInterruptPoll {
    public let actionContext: ActionContext

    private var audioPollingTask: Task<Void, Never>?
    private var audioPollingID = UUID()
    
    private let audioPollingInterval: Duration = .milliseconds(400)
    
    public init (actionContext: ActionContext) {
        self.actionContext = actionContext
    }
    
    // Start polling when an interruption begins.
    func start () {
        self.stop ()
        
        AppLog.info ("Starting audio polling")
        
        let pollingID = UUID ()
        audioPollingID = pollingID
        
        let session = AVAudioSession.sharedInstance()
        
        audioPollingTask = Task { [weak self] in
            var previousState: String?
            
            while !Task.isCancelled {
                guard let self,
                      self.audioPollingID == pollingID else {
                    break
                }
                
                let route = session.currentRoute.outputs
                    .map { "\($0.portType.rawValue):\($0.portName)" }
                    .joined(separator: ", ")
                
                let state = """
                otherAudio=\(session.isOtherAudioPlaying), \
                silenceSecondary=\(session.secondaryAudioShouldBeSilencedHint), \
                route=[\(route)]
                """
                
                // Log only when the state changes, to avoid flooding the log.
                if state != previousState {
                    AppLog.info ("[AudioPoll] \(Date()) \(state)")
                    
                    // This case works only when the audio is not piped thru Bluetooth.
                    // In this case, secondaryAudioShouldBeSilencedHint remains true.
                    if !session.secondaryAudioShouldBeSilencedHint {
                        playDispatch (actionContext: self.actionContext)
                        self.stop ()
                    }
                    previousState = state
                }
                
                do {
                    try await Task.sleep (for: self.audioPollingInterval)
                } catch {
                    break
                }
            }
        }
    }
    
    // Stop polling when the interruption ends or polling is no longer needed.
    func stop () {
        audioPollingID = UUID ()
        audioPollingTask?.cancel ()
        audioPollingTask = nil
    }
    
} // AudioInterruptPoll

#endif
