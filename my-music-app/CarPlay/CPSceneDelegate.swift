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
    var interfaceController: CPInterfaceController?
    
    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didConnect interfaceController: CPInterfaceController) {
        self.interfaceController = interfaceController
        
        let playlistManager = PlaylistManager.shared ()
        let playablesManager = PlayablesManager.shared ()
        let playlistTemplate = CPPlaylistTemplate (playlistManager: playlistManager, playablesManager: playablesManager)
        let listTemplate = playlistTemplate.getListTemplate ()
        interfaceController.setRootTemplate (listTemplate, animated: false, completion: nil)
    }
    
    func templateApplicationScene (_ templateApplicationScene: CPTemplateApplicationScene, didDisconnect interfaceController: CPInterfaceController, from window: CPWindow) {
            self.interfaceController = nil
        }
}
