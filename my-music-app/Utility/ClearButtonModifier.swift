//
//  ClearButtonModifier.swift
//  my-music-app
//
//  Created by Deepak Malkan on 4/16/26.
//

import SwiftUI

public struct ClearButtonModifier: ViewModifier {
    @Binding var text: String
    
    public func body(content: Content) -> some View {
        ZStack(alignment: .trailing) {
            content
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .imageScale(.medium)
                        .padding(.trailing, 8)
                }
                .accessibilityLabel("Clear text")
            }
        }
    }
}

public extension View {
    func clearableText(_ text: Binding<String>) -> some View {
        self.modifier(ClearButtonModifier(text: text))
    }
}
