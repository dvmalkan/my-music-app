//
//  CarPlaySceneDelegate.swift
//  my-music-app
//
//  Created by Deepak Malkan on 12/19/24.
//

// CarPlay App Lifecycle

import CarPlay
import Playlist

// Scene Delegate for CarPlay
class CPSceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    private var interfaceController: CPInterfaceController?
    private let playlistManager: PlaylistManager
    private let playablesManager: PlayablesManager
    private let cpPlaylist: CPPlaylist
    private let cpPlayables: CPPlayables

    override init () {
        my_music_appApp.initialize ()
        
        self.playlistManager = PlaylistManager.shared ()
        self.playablesManager = PlayablesManager.shared ()
        self.cpPlaylist = CPPlaylist (playlistManager: playlistManager)
        self.cpPlayables = CPPlayables (playablesManager: playablesManager)
    }
    
    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didConnect interfaceController: CPInterfaceController) {
        self.interfaceController = interfaceController
        
        self.cpPlaylist.updateListTemplate ()
        self.cpPlayables.updateListTemplate ()
        
        let tabBarTemplate = CPTabBarTemplate.init (templates: [cpPlaylist.cpListTemplate, cpPlayables.cpListTemplate])
        interfaceController.setRootTemplate (tabBarTemplate, animated: false, completion: nil)
        
        NotificationCenter.default.addObserver (self, selector: #selector (self.handleBasePlaylistChange), name: .basePlaylistChange, object: nil)
    }
    
    @objc func handleBasePlaylistChange (notification: NSNotification) {
        self.cpPlayables.updateListTemplate ()
    }
        
    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didDisconnect interfaceController: CPInterfaceController, from window: CPWindow) {
        self.interfaceController = nil
        NotificationCenter.default.removeObserver (self, name: .basePlaylistChange, object: nil)
        }
}
