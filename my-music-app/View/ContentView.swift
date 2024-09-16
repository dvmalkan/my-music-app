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
            List (attributeList) { attribute in
                NavigationLink {
                    MusicPlayer (playList: attribute.playList)
                } label: {
                    AttributeRow (attribute: attribute)
                }
            }
        } detail: {
            Text ("Select an item")
        }
    }
}

#Preview {
    ContentView()
}
