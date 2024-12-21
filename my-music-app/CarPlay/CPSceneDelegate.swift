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
        
        let playlistTemplate = cpPlaylist.getListTemplate ()
        let playablesTemplate = cpPlayables.getListTemplate ()
        
        let tabBarTemplate = CPTabBarTemplate.init (templates: [playlistTemplate, playablesTemplate])
        interfaceController.setRootTemplate (tabBarTemplate, animated: false, completion: nil)
    }
    
    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didDisconnect interfaceController: CPInterfaceController, from window: CPWindow) {
            self.interfaceController = nil
        }
}
