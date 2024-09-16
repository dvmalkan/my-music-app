//
//  AttributeRow.swift
//  my-music-app
//
//  Created by Deepak Malkan on 9/2/24.
//

import SwiftUI

struct AttributeRow : View {
    var attribute: Attribute
    
    var body: some View {
        Text (attribute.name)
    }
}

#Preview {
    AttributeRow (attribute: attributeList[0])
}
