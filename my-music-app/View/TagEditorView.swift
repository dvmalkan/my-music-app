//
//  TagEditorView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/14/26.
//

import SwiftUI
import Playlist

let MULTIPLE_VALUES = "<Multiple Values>"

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
            ForEach (tagProperties, id: \.self) { property in
                TagEditorRow (property: property, playables: playables,
                    onSetProperty: { value in
                        setProperty (property: property, value: value)
                    },
                )
            }
        }
        .navigationTitle ("Edit Tags")
    }

    // MARK: - Property Operations

    /// Stub for setting a property.
    ///
    /// For now this intentionally does not make any persistent change.
    private func setProperty (
        property: PlayableProperty,
        value: String
    ) {
        // TODO: Implement property persistence.
    }

} // TagEditorView


// MARK: - Tag Editor Row

private struct TagEditorRow: View {
    
    @FocusState private var isFocused: Bool
    
    private enum BooleanEditValue {
        case multiple
        case trueValue
        case falseValue
    }
    
    let property: PlayableProperty
    let playables: [Playable]
    let onSetProperty: (String) -> Void
    
    private var textValue: String {
        let propertyValues = playables.map {
            $0.playableItem.getProperty (property: property) ?? ""
        }
        
        guard let firstValue = propertyValues.first else {
            return ""
        }
        
        if propertyValues.allSatisfy ({ $0 == firstValue }) {
            return firstValue
        }
        
        return MULTIPLE_VALUES
    }
    
    private var booleanEditValue: BooleanEditValue? {
        let propertyValues = playables.map {
            $0.playableItem.getProperty (property: property) ?? ""
        }
        
        guard let firstValue = propertyValues.first else {
            return nil
        }
        
        guard propertyValues.allSatisfy ({ $0 == firstValue }) else {
            return .multiple
        }
        
        guard let value = Bool (firstValue) else {
            return nil
        }
        
        return value ? .trueValue : .falseValue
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
    
    // MARK: - Text Row
    private var textRow: some View {
        
        HStack {
            Text (property.displayName)
            
            Spacer()
            
            if textValue == MULTIPLE_VALUES {
                ZStack (alignment: .trailing) {
                    if textValue == MULTIPLE_VALUES && !isFocused {
                        Text (MULTIPLE_VALUES)
                            .foregroundStyle (.secondary)
                    }
                    
                    TextField ("",
                               text: Binding (
                                get: { "" },
                                set: { newValue in
                                    onSetProperty (newValue)
                                }
                               )
                    )
                    .multilineTextAlignment (.trailing)
                    .foregroundStyle (.secondary)
                    .focused ($isFocused)
                }
            } else {
                TextField ("",
                           text: Binding (
                            get: { textValue },
                            set: { newValue in
                                onSetProperty (newValue)
                            }
                           )
                )
                .multilineTextAlignment (.trailing)
                .foregroundStyle (.secondary)
            }
        }
    }
    
    // MARK: - Integer
    private var integerRow: some View {
        HStack {
            Text (property.displayName)
            
            Spacer()
            
            if textValue == MULTIPLE_VALUES {
                ZStack (alignment: .trailing) {
                    if textValue == MULTIPLE_VALUES && !isFocused {
                        Text (MULTIPLE_VALUES)
                            .foregroundStyle (.secondary)
                    }
                    
                    TextField ("",
                               text: Binding (
                                get: { "" },
                                set: { newValue in
                                    onSetProperty (newValue)
                                }
                               )
                    )
                    .keyboardType (.numberPad)
                    .multilineTextAlignment (.trailing)
                    .foregroundStyle (.secondary)
                    .monospacedDigit ()
                    .focused ($isFocused)
                }
            } else {
                TextField ("",
                           text: Binding (
                            get: { textValue },
                            set: { newValue in
                                onSetProperty (newValue)
                            }
                           )
                )
                .keyboardType (.numberPad)
                .multilineTextAlignment (.trailing)
                .foregroundStyle (.secondary)
                .monospacedDigit ()
            }
        } // HStack
    }
    
    // MARK: - Boolean
    private var booleanRow: some View {
        HStack {
            Text (property.displayName)
            
            Spacer ()
            
            switch booleanEditValue {
                
            case .trueValue, .falseValue:
                Toggle ("",
                        isOn: Binding (
                            get: { booleanEditValue == .trueValue ? true : false },
                            set: { newValue in
                                onSetProperty (String (newValue))
                            }
                        )
                )
                .labelsHidden ()
                
            case .multiple:
                Picker ( "",
                         selection: Binding (
                            get: {
                                switch booleanEditValue {
                                case .multiple:
                                    return "multiple"
                                case .trueValue:
                                    return "true"
                                case .falseValue:
                                    return "false"
                                case nil:
                                    return "multiple"
                                }
                            },
                            
                            set: { newValue in
                                switch newValue {
                                case "true":
                                    onSetProperty ("true")
                                case "false":
                                    onSetProperty ("false")
                                case "multiple":
                                    break
                                default:
                                    break
                                }
                            }
                         )
                ) {
                    Text (MULTIPLE_VALUES)
                        .tag ("multiple")
                    Text ("True")
                        .tag ("true")
                    Text ("False")
                        .tag ("false")
                }
                .pickerStyle (.menu)
                
            case nil:
                EmptyView ()
            }
        }
    } // booleanRow
} // TagEditorRow
