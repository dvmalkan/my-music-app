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
    private var didRegisterNowPlayingObserver = false

    override init () {
        let isInitialized = my_music_appApp.initialized
        if !isInitialized {
            my_music_appApp.initialize ()
        }
        
        self.playlistManager = PlaylistManager.shared ()
        self.playablesManager = PlayablesManager.shared ()
        self.settings = PlaylistSettings.shared ()
        self.cpPlaylist = CPPlaylist (playlistManager: playlistManager, playablesManager: playablesManager)
        self.cpPlayables = CPPlayables (playablesManager: playablesManager, settings: settings)
        
        self.lastPlaylistFilterText = ""
        self.lastPlayablesFilterText = ""
        
        // If my_music_appApp has already been initialized before CarPlay scene delegate is created, we need to update the cpPlayables Template
        // so that it shows play-next list correctly. for this we need to call updateListTemplate on cpPlayables.
        // If we do not do this, the play-next list appears null for the current selected Playlist.
        if isInitialized {
            self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterText)
            self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
        }
  }
    
    func setPrimaryRootTemplate () {
        guard let interfaceController = self.interfaceController else { return }
        
        // let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate, cpPlayables.songsListTemplate])
        let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate])
        interfaceController.setRootTemplate (tabBarTemplate, animated: false, completion: nil)
    }
    
    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didConnect interfaceController: CPInterfaceController) {
        self.interfaceController = interfaceController
        
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterText)
        // self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
        setPrimaryRootTemplate ()
        
        // let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate, cpPlayables.songsListTemplate])
        let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate])
        interfaceController.setRootTemplate (tabBarTemplate, animated: false, completion: nil)
        
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistAdd), name: .playlistAdd, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistDelete), name: .playlistDelete, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistRename), name: .playlistRename, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleBasePlaylistChange), name: .basePlaylistChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistFilterTextChange), name: .playlistFilterTextChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesFilterTextChange), name: .playablesFilterTextChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesSortOrderChange), name: .playablesSortOrderChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesGroupExpansionChange), name: .playablesGroupExpansionChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesSelectedChange), name: .playablesSelectedChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesSelectedLikeDislikeChange), name: .playablesSelectedLikeDislikeChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleGroupByChange), name: .groupByChange, object: nil)

       updateNowPlayingButtons ()
    }
    
    private func updateNowPlayingButtons () {
        /*
         let repeatButton = CPNowPlayingRepeatButton () {_ in
         settings.logInfo ("Repeat Handler")
         }
         let shuffleButton = CPNowPlayingShuffleButton () {_ in
         settings.logInfo ("Shuffle Handler")
         }
         */
        let isLikedImageName = self.playablesManager.isSelectedLikedImageName ()
        let likeImage = UIImage (systemName: isLikedImageName)
        let likeButton = CPNowPlayingImageButton (image: likeImage!) { _ in
            self.playablesManager.toggleSelectedLike ()
            self.updateNowPlayingButtons ()
        }
         
        let isDislikedImageName = self.playablesManager.isSelectedDislikedImageName ()
        let dislikeImage = UIImage (systemName: isDislikedImageName)
        let dislikeButton = CPNowPlayingImageButton (image: dislikeImage!) { _ in
            self.playablesManager.toggleSelectedDislike ()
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
        if self.settings.groupByModel.currentGroupBy != .None {
            nowPlayingButtons.append (backwardGroupButton)
            nowPlayingButtons.append (forwardGroupButton)
        }
        
        let cpNowPlayingTemplate = CPNowPlayingTemplate.shared
        cpNowPlayingTemplate.updateNowPlayingButtons (nowPlayingButtons)
        
        // cpNowPlayingTemplate.isAlbumArtistButtonEnabled = true
        cpNowPlayingTemplate.isUpNextButtonEnabled = true
        // cpNowPlayingTemplate.upNextTitle = "Up Next"
        if !didRegisterNowPlayingObserver {
            cpNowPlayingTemplate.add(self)
            didRegisterNowPlayingObserver = true
        }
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

    @objc func handlePlayablesGroupExpansionChange (notification: NSNotification) {
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
    }
    
    @objc func handlePlayablesSelectedChange (notification: NSNotification) {
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterText)
        self.updateNowPlayingButtons ()
    }

    @objc func handlePlayablesSelectedLikeDislikeChange (notification: NSNotification) {
        self.updateNowPlayingButtons ()
    }

    @objc func handleGroupByChange (notification: NSNotification) {
        self.updateNowPlayingButtons ()
    }

    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didDisconnect interfaceController: CPInterfaceController, from window: CPWindow) {
        self.interfaceController = nil
        
        NotificationCenter.default.removeObserver (self, name: .playlistAdd, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistDelete, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistRename, object: nil)
        NotificationCenter.default.removeObserver (self, name: .basePlaylistChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistFilterTextChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesFilterTextChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesSortOrderChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesGroupExpansionChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesSelectedChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playablesSelectedLikeDislikeChange, object: nil)
        
        CPNowPlayingTemplate.shared.remove (self)
        didRegisterNowPlayingObserver = false
        }
}

#endif

