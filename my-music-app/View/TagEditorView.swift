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

enum Mode {
    case ViewOnly
    case Edit
}

// MARK: - Tag Editor View
struct TagEditorView: View {

    let appContext: AppContext
    let playables: [Playable]
    let mode: Mode

    // Changes whenever the parent requests Save All.
    let saveAllToken: Int?
    let onPendingChanges: ((Bool) -> Void)?

    @State private var pendingProperties: Set<PlayableProperty> = []
    
    init (appContext: AppContext, playables: [Playable], mode: Mode, saveAllToken: Int? = nil, onPendingChanges: ((Bool) -> Void)? = nil) {
        self.appContext = appContext
        self.playables = playables
        self.mode = mode
        self.saveAllToken = saveAllToken
        self.onPendingChanges = onPendingChanges
    }
    
    private var tagProperties: [PlayableProperty] {

        let allEditable = PlayableProperty.getAllEditable ()

        if playables.count > 1 {
            return allEditable.filter { $0.canBeMultiEdited () }
        }

        return allEditable
    }
    
    private var playablesID: String {
        guard let maxID = playables.map (\.id).max() else {
            return ""
        }

        var bits = Array (repeating: "0", count: Int (maxID) + 1)

        for playable in playables {
            bits[Int (playable.id)] = "1"
        }

        return bits.joined ()
    }

    var body: some View {

        List {
            ForEach (tagProperties, id: \.self) { property in
                TagEditorRow (property: property, playables: playables, mode: mode, saveAllToken: saveAllToken,
                              onPendingChange: { hasChanges in
                    
                    if let onPendingChanges {
                        if hasChanges {
                            pendingProperties.insert (property)
                        } else {
                            pendingProperties.remove (property)
                        }
                        onPendingChanges (!pendingProperties.isEmpty)
                    }
                    
                },
                onSetProperty: { newValue in
                    setProperty (property: property, playables: playables, value: newValue)
                },
                )
                .id ("\(property)-\(playablesID)")
            }
        }
        .navigationTitle (mode == .ViewOnly ? "Properties" : "Edit Properties")
        
    }

    // MARK: - Functions
    
    /// Stub for setting a property.
    ///
    /// For now this intentionally does not make any persistent change.
    private func setProperty (property: PlayableProperty, playables: [Playable], value: String) {
        print ("Setting property for \(property), value = \(value)")
        for playable in playables {
            do {
                try playable.playableItem.setProperty (property: property, value: value)
            } catch {
                AppLog.error ("Cannot set property for \(playable.playableItem.getTitle ()). Error: \(error)")
            }
        }
    }

} // TagEditorView


// MARK: - Tag Editor Row
private struct TagEditorRow: View {

    private enum BooleanEditValue: String {
        case multiple
        case trueValue
        case falseValue
    }

    let property: PlayableProperty
    let playables: [Playable]
    let mode: Mode
    let saveAllToken: Int?
    let onPendingChange: (Bool) -> Void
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
                .foregroundStyle (hasChanges ? Color.accentColor : Color.primary)
                .fontWeight (hasChanges ? .semibold : .regular)
                .padding (.leading)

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
            case .Enum:
                enumEditor
            }
        }
        .onChange (of: saveAllToken) {
            save ()
        }
    }

    // MARK: - Text Editor
    private var textEditor: some View {

        MultiEditTextField (text: pendingValue ?? textValue, multiValuesText: MULTIPLE_VALUES) { newValue in
            save ()
        } onChange: { newValue in
            pendingValue = newValue
            hasChanges = true
            onPendingChange (true)
        }
        .disabled (mode == .ViewOnly)
    }

    // MARK: - Integer Editor
    private var integerEditor: some View {

        MultiEditTextField (text: pendingValue ?? textValue, multiValuesText: MULTIPLE_VALUES, keyboardType: .numberPad) { newValue in
            save ()
        } onChange: { newValue in
            pendingValue = newValue
            hasChanges = true
            onPendingChange (true)
        }
        .disabled (mode == .ViewOnly)
    }

    // MARK: - Boolean Editor
    private var booleanEditor: some View {
        Group {
            switch booleanEditValue {
            case .trueValue, .falseValue:
                Toggle ("", isOn: Binding (
                        get: {
                            if let pendingValue {
                                return pendingValue == String (true)
                            }
                            return booleanEditValue == .trueValue
                        },
                        set: { newValue in
                            pendingValue = String (newValue) // newValue is a Bool - so pendingValue can only be true or false
                            hasChanges = true
                            onPendingChange (true)
                        }
                    )
                )
                .labelsHidden ()
                .disabled (mode == .ViewOnly)

            case .multiple:
                Picker ("", selection: Binding (
                        get: {
                            if let pendingValue {
                                // Note pendingValue is never set to "multiple"
                                return pendingValue == "true" ? "true" : "false"
                            }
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
                                onPendingChange (true)
                            case "false":
                                pendingValue = "false"
                                hasChanges = true
                                onPendingChange (true)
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
                .tint (.primary)
                .disabled (mode == .ViewOnly)

            case nil:
                EmptyView ()
            }
        }
    }
    
    // MARK: - Enum Editor

    private var enumEditor: some View {

        Picker ("", selection: Binding<String> (
            get: {
                enumEditValue
            },

            set: { newValue in

                // Multiple Values is a display-only state.
                guard newValue != MULTIPLE_VALUES else {
                    return
                }

                pendingValue = newValue
                hasChanges = true
                onPendingChange (true)
            }
        )) {

            // Only show Multiple Values as a selection when there
            // actually are multiple Playables with different values.
            if playables.count > 1 {
                Text (MULTIPLE_VALUES)
                    .tag (MULTIPLE_VALUES)
            }

            ForEach (property.getEnumValues (), id: \.self) { value in
                Text (property.getEnumDisplayValue (value: value))
                    .tag (value)
            }
        }
        .pickerStyle (.menu)
        .tint (.primary)
        .disabled (mode == .ViewOnly)
    }
    
    // MARK: - Enum Value
    private var enumEditValue: String {
        // A pending value always takes precedence.
        if let pendingValue {
            return pendingValue
        }
        // Single selection.
        if playables.count == 1 {
            return playables[0].playableItem.getProperty (property: property) ?? ""
        }
        // Multiple selection.
        let propertyValues = playables.map { $0.playableItem.getProperty (property: property) ?? "" }
        guard let firstValue = propertyValues.first else { return "" }
        if propertyValues.allSatisfy ({ $0 == firstValue }) {
            return firstValue
        }
        return MULTIPLE_VALUES
    }

    // MARK: - Save
    private func save () {
        guard hasChanges, let pendingValue else {
            return
        }
        onSetProperty (pendingValue)
        self.pendingValue = nil
        hasChanges = false
        onPendingChange (false)
    }

} // TagEditorRow
