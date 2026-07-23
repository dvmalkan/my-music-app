//
//  ExportFileView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 7/21/26.
//

import SwiftUI
import Playlist

struct ExportFileView: View {

    @Environment(\.dismiss) private var dismiss

    let onExport: (URL, ExportPolicy) -> Void

    @State private var exportFolder: URL?
    @State private var exportPolicy: ExportPolicy = ExportPolicy.current
    @State private var showingFolderPicker = false

    var body: some View {
        NavigationStack {
            Form {
                Section ("Destination") {
                    HStack {
                        VStack (alignment: .leading) {
                            Label (displayPathTitle(for: exportFolder), systemImage: "folder.fill")
                                .font (.headline)

                            if let exportFolder {
                                Text (displayPath(for: exportFolder))
                                    .font (.caption)
                                    .foregroundStyle (.secondary)
                            }
                        }

                        Spacer ()

                        Button ("Choose…") {
                            showingFolderPicker = true
                        }
                    }
                }

                Section ("") {
                    Picker ("If File Exists", selection: $exportPolicy) {
                        ForEach (ExportPolicy.allCases) { policy in
                            Text (policy.title)
                                .tag (policy)
                        }
                    }
                    // .pickerStyle (.inline)
                    .pickerStyle (.menu)
                }
            }

            .navigationTitle ("Export")

            .toolbar {
                ToolbarItem (placement: .cancellationAction) {
                    Button ("Cancel") {
                        dismiss ()
                    }
                }

                ToolbarItem (placement: .confirmationAction) {

                    Button ("Export") {
                        guard let folder = exportFolder else { return }
                        onExport (folder, exportPolicy)
                        dismiss ()
                    }
                    .disabled (exportFolder == nil)
                }
            }
        } // NavigationStack

        .fileImporter (isPresented: $showingFolderPicker, allowedContentTypes: [.folder]) { result in

            switch result {
            case .success(let url):
                exportFolder = url
            case .failure(let error):
                print (error)
            }
        }
    } // View
    
    private func displayPathTitle (for url: URL?) -> String {
        guard let url else { return "No folder selected" }

        let path = url.path

        if path.contains("com~apple~CloudDocs") {
            return "iCloud Drive"
        }

        if path.contains("File Provider Storage") {
            return "File Provider"
        }

        if path.contains("/Documents/") {
            return "Documents"
        }

        return "Folder"
    }
    
    func displayPath (for url: URL, maxComponents: Int = 3) -> String {

        let components = url.pathComponents.filter { $0 != "/" }

        if components.count <= maxComponents {
            return components.joined (separator: "/")
        }

        return ".../" + components.suffix (maxComponents).joined(separator: "/")
    }
    
} // ExportFileView
