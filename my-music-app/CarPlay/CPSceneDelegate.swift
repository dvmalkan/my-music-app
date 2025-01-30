//
//  CarPlaySceneDelegate.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/19/24.
//

#if os(iOS)

// CarPlay App Lifecycle

import CarPlay
import Playlist

// Scene Delegate for CarPlay
class CPSceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate, CPNowPlayingTemplateObserver {
    private var interfaceController: CPInterfaceController?
    private let playlistManager: PlaylistManager
    private let playablesManager: PlayablesManager
    private let settings: PlaylistSettings
    private let cpPlaylist: CPPlaylist
    private let cpPlayables: CPPlayables
    
    private var lastPlaylistFilterText: String
    private var lastPlayablesFilterText: String

    override init () {
        my_music_appApp.initialize ()
        
        self.playlistManager = PlaylistManager.shared ()
        self.playablesManager = PlayablesManager.shared ()
        self.settings = PlaylistSettings.shared ()
        self.cpPlaylist = CPPlaylist (playlistManager: playlistManager)
        self.cpPlayables = CPPlayables (playablesManager: playablesManager, settings: settings)
        
        self.lastPlaylistFilterText = ""
        self.lastPlayablesFilterText = ""
    }
    
    func setPrimaryRootTemplate () {
        guard let interfaceController = self.interfaceController else { return }
        
        let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate, cpPlayables.songsListTemplate])
        interfaceController.setRootTemplate (tabBarTemplate, animated: false, completion: nil)
    }
    
    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didConnect interfaceController: CPInterfaceController) {
        self.interfaceController = interfaceController
        self.cpPlayables.set (interfaceController: interfaceController)
        
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterText)
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
        setPrimaryRootTemplate ()
        
        let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate, cpPlayables.songsListTemplate])
        interfaceController.setRootTemplate (tabBarTemplate, animated: false, completion: nil)
        
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistAdd), name: .playlistAdd, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistDelete), name: .playlistDelete, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistRename), name: .playlistRename, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleBasePlaylistChange), name: .basePlaylistChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistFilterTextChange), name: .playlistFilterTextChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesFilterTextChange), name: .playablesFilterTextChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesSortOrderChange), name: .playablesSortOrderChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesGroupByChange), name: .playablesGroupByChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesGroupExpansionChange), name: .playablesGroupExpansionChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesSelectedChange), name: .playablesSelectedChange, object: nil)
        
       updateNowPlayingButtons ()
    }
    
    private func updateNowPlayingButtons () {
        /*
         let repeatButton = CPNowPlayingRepeatButton () {_ in
         print ("Repeat Handler")
         }
         let shuffleButton = CPNowPlayingShuffleButton () {_ in
         print ("Shuffle Handler")
         }
         */
        let listPlayable = self.playablesManager.selectedListPlayable
        var isLiked = false
        if let isLikedValue = listPlayable?.playable.playableItem.getProperty (property: .Like) {
            isLiked = isLikedValue.bool ?? false
        }
        let likeImage = UIImage (systemName: isLiked ? "hand.thumbsup.fill" : "hand.thumbsup")
        let likeButton = CPNowPlayingImageButton (image: likeImage!) { _ in
            listPlayable?.playable.playableItem.toggleLike ()
            self.updateNowPlayingButtons ()
        }
         
        var isDisliked = false
        if let isDislikedValue = listPlayable?.playable.playableItem.getProperty (property: .Dislike) {
            isDisliked = isDislikedValue.bool ?? false
        }
        let dislikeImage = UIImage (systemName: isDisliked ? "hand.thumbsdown.fill" : "hand.thumbsdown")
        let dislikeButton = CPNowPlayingImageButton (image: dislikeImage!) { _ in
            listPlayable?.playable.playableItem.toggleDislike ()
            self.updateNowPlayingButtons ()
        }
        
        let backwardGroupImage = UIImage (systemName: "arrowshape.turn.up.backward.fill")
        let backwardGroupButton = CPNowPlayingImageButton (image: backwardGroupImage!) { _ in
            self.playablesManager.playPreviousGroup ()
        }
        let forwardGroupImage = UIImage (systemName: "arrowshape.turn.up.forward.fill")
        let forwardGroupButton = CPNowPlayingImageButton (image: forwardGroupImage!) { _ in
            self.playablesManager.playNextGroup ()
        }
        
        var nowPlayingButtons = [CPNowPlayingButton] ()
        nowPlayingButtons.append (likeButton)
        nowPlayingButtons.append (dislikeButton)
        nowPlayingButtons.append (backwardGroupButton)
        nowPlayingButtons.append (forwardGroupButton)
        
        let cpNowPlayingTemplate = CPNowPlayingTemplate.shared
        cpNowPlayingTemplate.updateNowPlayingButtons (nowPlayingButtons)
        
        // cpNowPlayingTemplate.isAlbumArtistButtonEnabled = true
        cpNowPlayingTemplate.isUpNextButtonEnabled = true
        // cpNowPlayingTemplate.upNextTitle = "Up Next"
        cpNowPlayingTemplate.add (self)
    }
    
    // Protocol NowPlayingTemplateObserver
    func nowPlayingTemplateUpNextButtonTapped (_ nowPlayingTemplate: CPNowPlayingTemplate) {
        guard let interfaceController = self.interfaceController else { return }
        interfaceController.pushTemplate (self.cpPlayables.upNextListTemplate, animated: false, completion: nil)
    }
    
    @objc func handlePlaylistAdd (notification: NSNotification) {
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterText)
    }
        
    @objc func handlePlaylistDelete (notification: NSNotification) {
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterText)
    }
        
    @objc func handlePlaylistRename (notification: NSNotification) {
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterText)
    }
        
    @objc func handleBasePlaylistChange (notification: NSNotification) {
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
    }
        
    @objc func handlePlaylistFilterTextChange (notification: NSNotification) {
        if playlistManager.filterText != self.lastPlaylistFilterText {
            self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterText)
            self.lastPlaylistFilterText = playlistManager.filterText
        }
    }
        
    @objc func handlePlayablesFilterTextChange (notification: NSNotification) {
        if playablesManager.filterText != self.lastPlayablesFilterText {
            self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
            self.lastPlayablesFilterText = playablesManager.filterText
        }
    }
    
    @objc func handlePlayablesSortOrderChange (notification: NSNotification) {
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
    }

    @objc func handlePlayablesGroupByChange (notification: NSNotification) {
        self.cpPlayables.handleGroupByChange (notification: notification)
        self.updateNowPlayingButtons ()
    }

    @objc func handlePlayablesGroupExpansionChange (notification: NSNotification) {
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
    }
    
    @objc func handlePlayablesSelectedChange (notification: NSNotification) {
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
        self.updateNowPlayingButtons ()
    }

    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didDisconnect interfaceController: CPInterfaceController, from window: CPWindow) {
        self.interfaceController = nil
        self.cpPlayables.set (interfaceController: nil)
        
        NotificationCenter.default.removeObserver (self, name: .playlistAdd, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistDelete, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistRename, object: nil)
        NotificationCenter.default.removeObserver (self, name: .basePlaylistChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistFilterTextChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesFilterTextChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesSortOrderChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesGroupByChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesGroupExpansionChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesSelectedChange, object: nil)
        }
}

#endif
