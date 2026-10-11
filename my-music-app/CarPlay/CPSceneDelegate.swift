//
//  CPSceneDelegate.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/19/24.
//

#if os(iOS)

// CarPlay App Lifecycle

import CarPlay
import Playlist
import MyUtilLib

// Scene Delegate for CarPlay
class CPSceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate, CPNowPlayingTemplateObserver {
    private var interfaceController: CPInterfaceController?
    private let appContext: AppContext
    private let playlistManager: PlaylistManager
    private let playablesManager: PlayablesManager
    private let settings: PlaylistSettings
    private let cpPlaylist: CPPlaylist
    private let cpPlayables: CPPlayables
    
    private var lastPlaylistFilterText: String
    private var lastPlayablesFilterText: String
    private var didRegisterNowPlayingObserver = false

    override init () {
        my_music_appApp.initialize ()
        
        AppLog.info ("In CPSceneDelegate.init")
        
        self.appContext = my_music_appApp.getAppContext ()
        self.playlistManager = appContext.playlistManager
        self.playablesManager = appContext.playablesManager
        self.settings = appContext.playlistSettings
        
        self.cpPlaylist = CPPlaylist (playlistManager: playlistManager, playablesManager: playablesManager)
        self.cpPlayables = CPPlayables (playablesManager: playablesManager, settings: settings)
        
        self.lastPlaylistFilterText = ""
        self.lastPlayablesFilterText = ""
  }
    
    deinit {
        self.deinitialize ()
    }
    
    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didConnect interfaceController: CPInterfaceController) {
        self.interfaceController = interfaceController
        
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterTextField)
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterTextField)

        // Set tabBarTemplate if the songsListTemplate also needs to be added
        // let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate, cpPlayables.songsListTemplate])
        let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate])
        interfaceController.setRootTemplate (tabBarTemplate, animated: false, completion: nil)

        updateCPNowPlayingTemplateButtons ()
        
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistAdd), name: .playlistAdd, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistDelete), name: .playlistDelete, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistRename), name: .playlistRename, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistSelectedChange), name: .playlistSelectedChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistLastPlayTimeChange), name: .playlistLastPlayTimeChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleBasePlaylistChange), name: .basePlaylistChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlaylistFilterTextChange), name: .playlistFilterTextChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesFilterTextChange), name: .playablesFilterTextChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesSortOrderChange), name: .playablesSortOrderChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesGroupExpansionChange), name: .playablesGroupExpansionChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesSelectedChange), name: .playablesSelectedChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handlePlayablesSelectedLikeDislikeChange), name: .playablesSelectedLikeDislikeChange, object: nil)
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleGroupByChange), name: .groupByChange, object: nil)
    }
    
    // Updates the CarPlay NowPlaying Template Buttons. Also Enables UpNext Button
    private func updateCPNowPlayingTemplateButtons () {
        AppLog.info ("In updateCPNowPlayingTemplateButtons")
        
        let likeImageName = self.playablesManager.getSelectedLikedImageName ()
        let likeImage = UIImage (systemName: likeImageName)
        let likeButton = CPNowPlayingImageButton (image: likeImage!) { _ in
            self.playablesManager.toggleSelectedLike ()
            self.updateCPNowPlayingTemplateButtons ()
        }
         
        let dislikeImageName = self.playablesManager.getSelectedDislikedImageName ()
        let dislikeImage = UIImage (systemName: dislikeImageName)
        let dislikeButton = CPNowPlayingImageButton (image: dislikeImage!) { _ in
            self.playablesManager.toggleSelectedDislike ()
            self.updateCPNowPlayingTemplateButtons ()
        }
        
        let backwardGroupImage = UIImage (systemName: "arrowshape.turn.up.backward.fill")
        let backwardGroupButton = CPNowPlayingImageButton (image: backwardGroupImage!) { _ in
            let actionContext = self.appContext.actionContext
            let actionManager = actionContext.actionManager
            
            do {
                let action = PlayPreviousGroupPlayableAction ()
                try actionManager.perform (action: action, actionContext: actionContext)
            } catch {
                // Not sure what to do, if it fails. We ignore it. The button is already disabled if there is no previous group to play.
            }
        }
        let forwardGroupImage = UIImage (systemName: "arrowshape.turn.up.forward.fill")
        let forwardGroupButton = CPNowPlayingImageButton (image: forwardGroupImage!) { _ in
            let actionContext = self.appContext.actionContext
            let actionManager = actionContext.actionManager
            
            do {
                let action = PlayNextGroupPlayableAction ()
                try actionManager.perform (action: action, actionContext: actionContext)
            } catch {
                // Not sure what to do, if it fails. We ignore it. The button is already disabled if there is no next group to play.
            }
        }
        
        var nowPlayingButtons = [CPNowPlayingButton] ()
        nowPlayingButtons.append (likeButton)
        nowPlayingButtons.append (dislikeButton)
        if self.playablesManager.hasGroups () {
            nowPlayingButtons.append (backwardGroupButton)
            nowPlayingButtons.append (forwardGroupButton)
        }
        
        let cpNowPlayingTemplate = CPNowPlayingTemplate.shared
        cpNowPlayingTemplate.updateNowPlayingButtons (nowPlayingButtons)
        
        // cpNowPlayingTemplate.isAlbumArtistButtonEnabled = true
        
        cpNowPlayingTemplate.isUpNextButtonEnabled = true
        // cpNowPlayingTemplate.upNextTitle = "Up Next"
        if !didRegisterNowPlayingObserver {
            cpNowPlayingTemplate.add (self)
            didRegisterNowPlayingObserver = true
        }
    }
    
    // Protocol NowPlayingTemplateObserver
    func nowPlayingTemplateUpNextButtonTapped (_ nowPlayingTemplate: CPNowPlayingTemplate) {
        guard let interfaceController = self.interfaceController else { return }
        interfaceController.pushTemplate (self.cpPlayables.upNextListTemplate, animated: false, completion: nil)
    }
    
    @objc func handlePlaylistAdd (notification: NSNotification) {
        AppLog.info ("handlePlaylistAdd")
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterTextField)
    }
        
    @objc func handlePlaylistDelete (notification: NSNotification) {
        AppLog.info ("handlePlaylistDelete")
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterTextField)
    }
        
    @objc func handlePlaylistRename (notification: NSNotification) {
        AppLog.info ("handlePlaylistRename")
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterTextField)
    }
        
    @objc private func handlePlaylistSelectedChange (notification: NSNotification) {
        AppLog.info ("handlePlaylistSelectedChanged")
        
        // guard let selectedId = playlistManager.selectedId else { return }
        // let basePlaylist = playlistManager.getPlaylist (id: selectedId)
        // playablesManager.set (basePlaylist: basePlaylist!, propagateChange: true)
        
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterTextField)
    }

    @objc func handlePlaylistLastPlayTimeChange (notification: NSNotification) {
        AppLog.info ("handlePlaylistLastPlayTimeChange")
        self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterTextField)
    }
        
    @objc func handleBasePlaylistChange (notification: NSNotification) {
        AppLog.info ("handleBasePlaylistChange")
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterTextField)
        self.updateCPNowPlayingTemplateButtons ()
    }
        
    @objc func handlePlaylistFilterTextChange (notification: NSNotification) {
        AppLog.info ("handlePlaylistFilterTextChange")
        if playlistManager.filterTextField != self.lastPlaylistFilterText {
            self.cpPlaylist.updateListTemplate (filterText: playlistManager.filterTextField)
            self.lastPlaylistFilterText = playlistManager.filterTextField
        }
    }
        
    @objc func handlePlayablesFilterTextChange (notification: NSNotification) {
        AppLog.info ("handlePlayablesFilterTextChange")
        if playablesManager.filterTextField != self.lastPlayablesFilterText {
            self.cpPlayables.updateListTemplate (filterText: playablesManager.filterTextField)
            self.lastPlayablesFilterText = playablesManager.filterTextField
        }
    }
    
    @objc func handlePlayablesSortOrderChange (notification: NSNotification) {
        AppLog.info ("handlePlayablesSortOrderChange")
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterTextField)
    }

    @objc func handlePlayablesGroupExpansionChange (notification: NSNotification) {
        AppLog.info ("handlePlayablesGroupExpansionChange")
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterTextField)
    }
    
    @objc func handlePlayablesSelectedChange (notification: NSNotification) {
        AppLog.info ("handlePlayablesSelectedChange")
        self.cpPlayables.updateListTemplate (filterText: playablesManager.filterTextField)
        self.updateCPNowPlayingTemplateButtons ()
    }

    @objc func handlePlayablesSelectedLikeDislikeChange (notification: NSNotification) {
        AppLog.info ("handlePlayablesSelectedLikeDislikeChange")
        self.updateCPNowPlayingTemplateButtons ()
    }

    @objc func handleGroupByChange (notification: NSNotification) {
        AppLog.info ("handleGroupByChange")
        self.updateCPNowPlayingTemplateButtons ()
    }

    func deinitialize () {
        self.interfaceController = nil
        
        NotificationCenter.default.removeObserver (self, name: .playlistAdd, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistDelete, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistRename, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistSelectedChange, object: nil)
        NotificationCenter.default.removeObserver (self, name: .playlistLastPlayTimeChange, object: nil)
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

    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didDisconnect interfaceController: CPInterfaceController, from window: CPWindow) {
        self.deinitialize ()
        }
} // CPSceneDelegate

#endif

