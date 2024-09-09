//
//  SpeechSynthesizerHandler.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/6/24.
//

import Foundation
import AVKit

struct SpeechSynthesizerHandler {
    private let speechSynthesizer = AVSpeechSynthesizer ()

    func speak (text: String) {
        let utterance = AVSpeechUtterance (string: text)
        utterance.pitchMultiplier = 1.0
        utterance.rate = 0.5
        utterance.volume = 100
        utterance.voice = AVSpeechSynthesisVoice (language: "en-US")
        speechSynthesizer.speak(utterance)
    }
}
