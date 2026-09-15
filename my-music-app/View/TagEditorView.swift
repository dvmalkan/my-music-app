//
//  TagEditorView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/14/26.
//

import SwiftUI
import Playlist

// MARK: - Tag Editor View

struct TagEditorView: View {
    let appContext: AppContext
    let playables: [Playable]

    private var tagProperties: [PlayableProperty] {
        let allEditable = PlayableProperty.getAllEditable ()
        
        if playables.count > 1 {
            return allEditable.filter { $0.canBeMultiEdited () }
        }
        return allEditable
    }

    var body: some View {
        List {
            ForEach(tagProperties, id: \.self) { property in
                TagEditorRow(
                    property: property,
                    playables: playables
                )
            }
        }
        .navigationTitle("Edit Tags")
    }
} // TagEditorView


// MARK: - Tag Editor Row
private struct TagEditorRow: View {
    let property: PlayableProperty
    let playables: [Playable]
    
    private var propertyValues: [String] {
        playables.map {
            $0.playableItem.getProperty (property: property) ?? ""
        }
    }
    
    private var textValue: String {
        guard let firstValue = propertyValues.first else {
            return ""
        }
        
        if propertyValues.allSatisfy ({ $0 == firstValue }) {
            return firstValue
        }
        
        return "<multiple values>"
    }
    
    private var booleanValue: Bool? {
        guard let firstValue = propertyValues.first else {
            return nil
        }
        
        guard propertyValues.allSatisfy ({ $0 == firstValue }) else {
            return nil
        }
        
        return Bool (firstValue)
    }
    
    var body: some View {
        switch property.type {
        case .Text:
            textRow
            
        case .Integer:
            integerRow
            
        case .Boolean:
            booleanRow
            
        case .Date:
            textRow
        }
    }
    
    private var textRow: some View {
        HStack {
            Text (property.displayName)
            
            Spacer()
            
            Text(textValue)
                .foregroundStyle (.secondary)
                .multilineTextAlignment (.trailing)
        }
    }
    
    private var integerRow: some View {
        HStack {
            Text(property.displayName)
            
            Spacer()
            
            Text(textValue)
                .foregroundStyle (.secondary)
                .monospacedDigit ()
        }
    }
    
    private var booleanRow: some View {
        HStack {
            Text(property.displayName)
            
            Spacer()
            
            if let value = booleanValue {
                Toggle("", isOn: .constant (value))
                    .labelsHidden ()
                    .disabled (true)
            } else {
                if propertyValues.count > 1 {
                    Text("<multiple values>")
                        .foregroundStyle (.secondary)
                } else {
                    Text("")
                        .foregroundStyle (.secondary)
                }
            }
        }
    }
}
