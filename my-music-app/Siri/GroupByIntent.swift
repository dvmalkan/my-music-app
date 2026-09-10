//
//  GroupByIntent.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/7/26.
//

import AppIntents
import Playlist

struct GroupByIntent: AppIntent {

    static let title: LocalizedStringResource = "Group By"

    @Parameter(title: "Group By")
    var groupBy: GroupBy
    
    static var parameterSummary: some ParameterSummary {
        Summary ("Group By \(\.$groupBy)")
    }
        
    @MainActor
    func perform () async throws -> some IntentResult & ProvidesDialog {

        let appContext = my_music_appApp.getAppContext()
        let actionContext = appContext.actionContext
        let actionManager = actionContext.actionManager

        do {
            let action = SetGroupBySettingsAction (groupByString: groupBy.rawValue)
            try actionManager.perform (action: action, actionContext: actionContext)
            return .result (dialog: IntentDialog("Grouping by \(groupBy.rawValue)."))
        } catch {
            return .result (dialog: IntentDialog ("Failed to set Group By to \(groupBy.rawValue)."))
        }
    }
}
