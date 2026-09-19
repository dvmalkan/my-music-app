//
//  TagEditorView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/14/26.
//

import SwiftUI
import Playlist
import MyUtilLib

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
    
    private var playablesID: String {
        return String (playables.reduce (0) { result, playable in
            result + playable.id.hashValue
        })
    }

    var body: some View {

        List {
            ForEach (tagProperties, id: \.self) { property in
                TagEditorRow (property: property, playables: playables,
                    onSetProperty: { value in
                        setProperty (property: property, value: value)
                    },
                )
                .id ("\(property)-\(playablesID)")
            }
        }
        .navigationTitle ("Edit Tags")
    }

    // MARK: - Functions
    
    /// Stub for setting a property.
    ///
    /// For now this intentionally does not make any persistent change.
    private func setProperty (property: PlayableProperty, value: String) {
        print ("Setting property for \(property), value = \(value)")
        // TODO: Implement property persistence.
    }

} // TagEditorView


// MARK: - Tag Editor Row
private struct TagEditorRow: View {

    private enum BooleanEditValue {
        case multiple
        case trueValue
        case falseValue
    }

    let property: PlayableProperty
    let playables: [Playable]
    let onSetProperty: (String) -> Void

    @State private var pendingValue: String?
    @State private var hasChanges = false

    private let buttonIconSize = 30.0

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

        HStack {
            Text (property.displayName)

            Spacer ()

            switch property.type {
            case .Text:
                textEditor
            case .Integer:
                integerEditor
            case .Boolean:
                booleanEditor
            case .Date:
                textEditor
            }

            Button {
                save()
            } label: {
                Group {
                    if hasChanges {
                        Image (systemName: "square.and.arrow.down")
                    } else {
                        Color.clear
                    }
                }
                .frame (width: buttonIconSize, height: buttonIconSize)
            }
            .buttonStyle (.borderless)
            .disabled (!hasChanges)
            // .padding ()
        }
    }

    // MARK: - Text Editor
    private var textEditor: some View {

        MultiEditTextField (text: textValue, multiValuesText: MULTIPLE_VALUES) { newValue in
            save ()
        } onChange: { newValue in
            pendingValue = newValue
            hasChanges = true
        }
    }

    // MARK: - Integer Editor
    private var integerEditor: some View {

        MultiEditTextField (text: textValue, multiValuesText: MULTIPLE_VALUES, keyboardType: .numberPad) { newValue in
            save ()
        } onChange: { newValue in
            pendingValue = newValue
            hasChanges = true
        }
    }

    // MARK: - Boolean Editor
    private var booleanEditor: some View {
        Group {
            switch booleanEditValue {
            case .trueValue, .falseValue:
                Toggle ("", isOn: Binding (
                        get: {
                            booleanEditValue == .trueValue
                        },
                        set: { newValue in
                            pendingValue = String (newValue)
                            hasChanges = true
                        }
                    )
                )
                .labelsHidden ()

            case .multiple:
                Picker ("", selection: Binding (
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
                                pendingValue = "true"
                                hasChanges = true
                            case "false":
                                pendingValue = "false"
                                hasChanges = true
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
    }

    // MARK: - Save
    private func save () {
        guard let pendingValue else {
            return
        }
        onSetProperty (pendingValue)
        self.pendingValue = nil
        hasChanges = false
    }

} // TagEditorRow
