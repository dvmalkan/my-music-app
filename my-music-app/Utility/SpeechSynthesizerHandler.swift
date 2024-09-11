//
//  SpeechSynthesizerHandler.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/6/24.
//

import Foundation
import AVKit

struct SpeechSynthesizerHandler {
    // define speechSynthersize as 'var' rather than 'let' to avoid 'Unable to list voice folder' error.
    // see: https://stackoverflow.com/questions/76776262/how-to-fix-av-speech-synthesizer-error-unable-to-list-voice-folder-even-after
    private var speechSynthesizer = AVSpeechSynthesizer ()

    func speak (text: String) {
        let utterance = AVSpeechUtterance (string: text)
        utterance.pitchMultiplier = 1.0
        utterance.rate = 0.5
        utterance.volume = 100
        utterance.voice = AVSpeechSynthesisVoice (language: "en-US")
        speechSynthesizer.speak(utterance)
    }
}
