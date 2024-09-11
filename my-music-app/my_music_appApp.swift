//
//  my_music_appApp.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI

@main
struct my_music_appApp: App {
    @State private var musicData = MusicData.get ()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment (musicData)
        }
    }
}
