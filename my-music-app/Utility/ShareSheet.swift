//
//  ShareSheet.swift
//  my-music-app
//
//  Created by Deepak Malkan on 2/7/26.
//

import UIKit
import SwiftUI

struct ShareSheet: UIViewControllerRepresentable {

    let url: URL

    func makeUIViewController (context: Context) -> UIActivityViewController {
        UIActivityViewController (
            activityItems: [url],
            applicationActivities: nil
        )
    }

    func updateUIViewController (
        _ uiViewController: UIActivityViewController,
        context: Context
    ) {}
}
