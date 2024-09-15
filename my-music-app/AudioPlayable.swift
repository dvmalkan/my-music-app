//
//  MusicFile.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/3/24.
//

import Foundation
import AVKit

/// A Playable that is based on AVAudioPlayer. An AVAudioPlayer works on music files embedded in the application target's resource bundle.
/// It is mainly used to test the Music Player in the simulator.
class AudioPlayable: PlayableItem {
    var suffix: String
    
    override var url: URL? {
        Bundle.main.url (forResource: name, withExtension: suffix)
    }
    
    private var audioPlayer: AVAudioPlayer? = nil
    private var audioPlayerHandler: AudioPlayerHandler? = nil
    
    static private var currentAudioPlayer: AVAudioPlayer? = nil
    
    init (id: Int, name: String, suffix suffixIn: String) {
        suffix = suffixIn
        super.init (id: id, name: name)
    }
    
    private func getAudioPlayer () -> AVAudioPlayer? {
        guard let url = self.url else {
            print ("Audio file not found")
            return nil
        }
        return try! AVAudioPlayer (contentsOf: url)
    }
    
    override func play () {
        if audioPlayer == nil {
            audioPlayer = getAudioPlayer()
        }
        
        if AudioPlayable.currentAudioPlayer != nil && audioPlayer != AudioPlayable.currentAudioPlayer {
            AudioPlayable.currentAudioPlayer!.stop ()
        }
        
        audioPlayer!.prepareToPlay ()
        audioPlayer!.play ()
        
        audioPlayerHandler = AudioPlayerHandler (audioPlayable: self)
        finishedPlaying = false
        
        AudioPlayable.currentAudioPlayer = audioPlayer
    }
    
    override func playAt (atTime: Double) {
        if audioPlayer != nil {
            audioPlayer!.currentTime = atTime
        }
    }
    
    override func isPlaying() -> Bool {
        return audioPlayer != nil && audioPlayer!.isPlaying
    }
    
    override func pause () {
        if audioPlayer != nil {
            audioPlayer!.pause ()
        }
    }
    
    override func stop () {
        if audioPlayer != nil {
            audioPlayer!.stop ()
        }
    }
    
    override func getDuration() -> TimeInterval {
        if audioPlayer != nil {
            return audioPlayer!.duration
        }
        return 0
    }
    
    override func getCurrentTime () -> TimeInterval {
        if audioPlayer != nil {
            return audioPlayer!.currentTime
        }
        return 0
    }
    
    func registerHandler (audioPlayerHandler: AudioPlayerHandler) {
        audioPlayer?.delegate = audioPlayerHandler
    }

    func printMetaData () {
        let musicFileURL = Bundle.main.url (forResource: name, withExtension: suffix)
        if musicFileURL == nil {
            print ("Metadata fail")
            return
        }
        
        let asset = AVAsset (url: musicFileURL!)
        let metadata = asset.metadata
        
        print ("**** Printing meta data")
        for item in metadata {
            print ("metadata item = \(item)")
        }
    }
}
