//
//  ContentView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI


struct ContentView: View {
    var body: some View {
        Text ("Songs List")
            .font (.title)
        
        Spacer ()
        
        NavigationSplitView {
            List (playableSourceList) { playableSource in
                NavigationLink {
                    MusicPlayer (playList: playableSource.playList)
                } label: {
                    PlayableSourceRow (playableSource: playableSource)
                }
            }
        } detail: {
            Text ("Select a playable source")
        }
    }
}

#Preview {
    ContentView()
}
