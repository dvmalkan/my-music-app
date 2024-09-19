//
//  ContentView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI


struct ContentView: View {

    var body: some View {
        Text ("yo..play")
            .font (.title)
        
        Spacer ()
        
        NavigationStack {
            List (PlayableSource.playableSources!) { playableSource in
                NavigationLink {
                    MusicPlayer (playablesProvider: PlayablesProvider (masterPlayables: playableSource.playables!))
                } label: {
                    PlayableSourceRow (playableSource: playableSource)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
