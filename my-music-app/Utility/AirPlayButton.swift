//
//  AirPlayButton.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/18/25.
//

import SwiftUI
import AVKit
import MediaPlayer

struct AirPlayButton: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let view = AVRoutePickerView()
        // view.tintColor = .white
        // view.activeTintColor = .systemBlue
        return view
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}
