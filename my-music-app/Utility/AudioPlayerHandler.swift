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
    var m_musicPlayer: MusicPlayer
    private var m_audioPlayer: AVAudioPlayer
    var myTimer: Timer? = nil

    init (musicPlayer: MusicPlayer) {
        m_musicPlayer = musicPlayer
        m_audioPlayer = musicPlayer.audioPlayer!

        super.init ()
        
        m_audioPlayer.delegate = self
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        print ("In audioPlayerDidFinishPlaying")
        m_musicPlayer.playNext ()
    }
}
