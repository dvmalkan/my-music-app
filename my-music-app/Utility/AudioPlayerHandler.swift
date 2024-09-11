//
//  AudioPlayerHandler.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/4/24.
//

import Foundation
import SwiftUI
import AVFoundation

class AudioPlayerHandler: NSObject, AVAudioPlayerDelegate {
    var audioPlayable: AudioPlayable

    init (audioPlayable audioPlayableIn: AudioPlayable) {
        audioPlayable = audioPlayableIn
        super.init ()
        
        audioPlayable.registerHandler (audioPlayerHandler: self)
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        print ("In audioPlayerDidFinishPlaying")
        audioPlayable.finishedPlaying = true
    }
}
