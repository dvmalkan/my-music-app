//
//  Playable.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/10/24.
//

import Foundation

/// A protocol that represents a music/audio item that can be played.
protocol Playable {
    func play ()
    func playAt (atTime: Double)
    func isPlaying () -> Bool
    func pause ()
    func stop ()
    func getDuration () -> TimeInterval
    func getCurrentTime () -> TimeInterval
}

/// A base class that represents a music/audio item
/// The observations mechanism implementation is based on: https://www.swiftbysundell.com/articles/observers-in-swift-part-1/
/// Essentially we have created our own observations (or state changed propagation) mechanism, since we want to call a function of the observer
/// when the 'PlayableItem" finishes playing (as represented by the var finishedPlaying) rather than just send a generic update to the observer's view.
/// At some point, we can generalize the implementation into a set of macros (TBD).
class PlayableItem : Playable, Hashable, Identifiable {
    let id: Int
    let name: String
    
    // URL is a readonly computed property, that sub-types are expected to implement
    var url: URL? {
       return nil
    }

    var finishedPlaying: Bool = false {
        didSet {
            if finishedPlaying {
                stateFinishedPlayingChanged ()
            }
        }
    }
    
    // Part of the observations mechanism.
    private var observerList = [ObjectIdentifier : Observer] ()

    init (id idIn: Int, name: String) {
        id = idIn
        self.name = name
    }
    
    // To conform with Equatable protocol
    static func == (lhs: PlayableItem, rhs: PlayableItem) -> Bool {
        return lhs.id == rhs.id
    }

    // To conform with Hashable protocol
    func hash (into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    func play () {
        print ("Playable:play () not implemented by base class PlayableItem")
    }
    func playAt (atTime: Double) {
        print ("Playable:playAt () not implemented by base class PlayableItem")
    }
    func isPlaying () -> Bool {
        print ("Playable:isPlaying () not implemented by base class PlayableItem")
        return false
    }
    func pause () {
        print ("Playable:pause () not implemented by base class PlayableItem")
    }
    func stop () {
        print ("Playable:stop () not implemented by base class PlayableItem")
    }
    func getDuration () -> TimeInterval {
        print ("Playable:getDuration () not implemented by base class PlayableItem")
        return 0
    }
    func getCurrentTime () -> TimeInterval {
        print ("Playable:getCurrentTime () not implemented by base class PlayableItem")
        return 0
    }
    
    func printMetaData () {
        print ("No metadata")
    }

}

// Part of the Observations mechanism
private extension PlayableItem {
    struct Observer {
        weak var playableObserver: PlayableObserver?
    }
    
    func stateFinishedPlayingChanged () {
        for (id, observer) in observerList {
            guard let observer = observer.playableObserver else {
                observerList.removeValue (forKey: id)
                continue
            }
            
            observer.playableFinishedPlaying ()
        }
    }
}
    
extension PlayableItem {
    func addObserver (observer: PlayableObserver) {
        let id = ObjectIdentifier (observer)
        observerList[id] = Observer (playableObserver: observer)
    }
    
    func removeObserver (observer: PlayableObserver) {
        let id = ObjectIdentifier (observer)
        observerList.removeValue (forKey: id)
    }
}

// The protocol defines the set of state changed response methods that a PlayableObserver implements. For now we have only one.
protocol PlayableObserver: AnyObject {
    func playableFinishedPlaying ()
}

extension PlayableObserver {
    // Have a default implementation. Currently, it is redundant. But when we have >1 methods in the PlayableObserver, then
    // it is helpful to have default implementations. This allows the observer to respond to only a subset of the state changed response
    // methods, not all.
    func playableFinishedPlaying () { }
}
