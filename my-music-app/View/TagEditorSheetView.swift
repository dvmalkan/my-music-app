//
//  TagEditorSheetView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/14/26.
//

import SwiftUI
import Playlist

struct TagEditorSheetView: View {
    
    let appContext: AppContext
    let playables: [Playable]
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var hasPendingChanges = false
    @State private var saveAllToken = 0
    
    var body: some View {
        
        NavigationStack {
            TagEditorView (appContext: appContext, playables: playables, mode: .Edit, saveAllToken: saveAllToken,
                           onPendingChanges: { hasChanges in
                hasPendingChanges = hasChanges
            }
            )
            .toolbar {
                if hasPendingChanges {
                    ToolbarItem (placement: .principal) {
                        HStack {
                            Spacer ()
                            
                            Button ("Save") {
                                saveAllToken += 1
                            }
                            
                            Spacer ()
                            
                            Button ("Cancel") {
                                dismiss ()
                            }
                            .padding (.trailing)
                        }
                    }
                } else {
                    ToolbarItem (placement: .principal) {
                        Button ("Done") {
                            dismiss ()
                        }
                    }
                }
            }
        }
    }
}
