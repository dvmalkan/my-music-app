//
//  ImportFileView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 7/29/26.
//
import SwiftUI
import MyUtilLib

struct ImportFileView: View {
    @Environment(\.dismiss) private var dismiss
    let onImport: ([URL]) -> Void

    @State private var showFileImporter = false
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {

        NavigationStack {
            VStack (spacing: 20) {
                Text ("Select one or more audio files to import.")
                    .multilineTextAlignment (.center)
                    .foregroundStyle (.secondary)

                Button ("Choose Files...") {
                    showFileImporter = true
                }
                .buttonStyle (.borderedProminent)

                Spacer ()
            }
            .padding ()

            .navigationTitle ("Import Songs from File")

            .toolbar {

                ToolbarItem (placement: .cancellationAction) {

                    Button ("Cancel") {
                        dismiss ()
                    }
                }
            }
        }
        .fileImporter (isPresented: $showFileImporter, allowedContentTypes: [.audio], allowsMultipleSelection: true) { result in
            switch result {
            case .success (let urls):
                dismiss ()
                onImport (urls)
            case .failure (let error):
                let message = "File Choose failed:\(error)"
                AppLog.error (message)
                alertMessage = message
                showAlert = true
            }
        } // .fileImporter .. for import
        .alert (alertMessage, isPresented: $showAlert) {
            Button ("OK", role: .none) { }
        }
    } // View
}
