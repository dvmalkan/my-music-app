//
//  CPGroupBy.swift
//  my-music-app
//
//  Created by Deepak Malkan on 1/15/25.
//

#if os(iOS)

import SwiftUI
import Playlist
import CarPlay
import MyUtilLib

class CPGroupBy {
    var playablesManager: PlayablesManager
    let settings: PlaylistSettings
    private var interfaceController: CPInterfaceController?
    private var cpListTemplate: CPListTemplate

    init (playablesManager: PlayablesManager, settings: PlaylistSettings) {
        self.playablesManager = playablesManager
        self.settings = settings
        cpListTemplate = CPListTemplate (title: "Group By", sections: [])
    }
    
    func set (interfaceController: CPInterfaceController?) {
        self.interfaceController = interfaceController
    }
    
    @objc func handleGroupByChange (notification: NSNotification) {
        guard let interfaceController = self.interfaceController else { return }
        let templates = interfaceController.templates
        
        // Check if cpListTemplate is the top template, else do not process
        let count = templates.count
        if templates[count - 1] == cpListTemplate {
            self.updateListTemplate ()
        }
    }
    
    private func updateListTemplate () {
        let groupByListSection = buildGroupByListSection ()

        var sections = [CPListSection] ()
        sections.append (groupByListSection)
        cpListTemplate.updateSections (sections)
    }
    
    private func buildGroupByListSection () -> CPListSection {
        var items = [CPListItem] ()
        
        let groupByModel = self.settings.groupByModel
        for selectedGroupBy in groupByModel.selectedGroupByList {
            if selectedGroupBy.isSelected {
                let groupByValue = selectedGroupBy.item.rawValue
                let uiImage = UIImage (systemName: selectedGroupBy.item == playablesManager.groupBy ? "checkmark.circle.fill" : "checkmark.circle")
                let item = CPListItem (text: groupByValue, detailText: "", image: uiImage)
                item.handler = { selectableItem, completion in
                    groupByModel.setCurrentFrom (groupBy: selectedGroupBy.item, propagateChange: true)
                    self.playablesManager.set (groupBy: groupByModel.currentGroupBy, propagateChange: true)
                    completion ()
                } // handler
                items.append (item)
            }
        }
        return CPListSection (items: items)
    }
    
    func buildRowListSection () -> CPListSection {
        var textStrings = [String] ()
        var images = [UIImage] ()
        for selectedGroupBy in self.settings.groupByModel.selectedGroupByList {
            if selectedGroupBy.isSelected {
                let uiImage = UIImage (systemName: selectedGroupBy.item == playablesManager.groupBy ? "checkmark.circle.fill" : "checkmark.circle")
                images.append (uiImage!)
                let groupByValue = selectedGroupBy.item.rawValue
                textStrings.append (groupByValue)
            }
        }
        
        let title = "Group By: \(playablesManager.groupBy.rawValue)"
        let rowItem = CPListImageRowItem (text: title, images: images, imageTitles: textStrings)
        rowItem.handler = { selectableItem, completion in
            guard let interfaceController = self.interfaceController else {
                completion ()
                return
            }
            
            self.updateListTemplate ()
            interfaceController.pushTemplate (self.cpListTemplate, animated: false, completion: nil)
            
            completion ()
        }
        
        rowItem.listImageRowHandler = { listImageRowItem, rowIndex, completion in
            let groupByModel = self.settings.groupByModel
            
            groupByModel.setCurrentFrom (rawValue: listImageRowItem.imageTitles[rowIndex], propagateChange: true)
            self.playablesManager.set (groupBy: groupByModel.currentGroupBy, propagateChange: true)
            completion ()
        }
        let cpListSection = CPListSection (items: [rowItem])
        return cpListSection
    }
}

#endif
