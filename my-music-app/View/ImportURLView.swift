//
//  ImportURLView.swift
//  my-music-app
//
//  Created by Deepak Malkan on 7/17/26.
//

import SwiftUI

enum ImportStatus {
    case idle
    case checking
    case checked
}

struct ImportURLView: View {
    
    @Environment(\.dismiss) private var dismiss
    @State private var urlString = ""
    @State private var importStatus: ImportStatus = .idle
    @State private var checkStatus: URL.CheckStatus?
    @State private var checkedURL: URL?
    
    let onImport: (URL) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section ("Supported URL Imports") {
                    Text ("""
                    • Audio files (.mp3, .m4a, .flac, etc.)
                    """)
                    // Add below two lines if we support Zip and M3U Playlists in future.
                    // [Future] • ZIP archives of audio files
                    // [Future] • M3U/M3U8 playlists

                    TextField ("", text:$urlString, prompt: Text ("Enter Song URL"))
                        .padding ()
#if os(iOS)
                        .textInputAutocapitalization (.never)
#endif
                        .disableAutocorrection (true)
                        .border (.blue, width: 1)
                        .clipShape (RoundedRectangle (cornerRadius: 12))
                        .clearableText ($urlString)
                        .keyboardType (.URL)
                    HStack {
                        Spacer ()
                        Button ("Check URL") {
                            guard let url = URL (string: urlString) else {
                                checkStatus = URL.CheckStatus.failed ("Invalid URL.")
                                return
                            }

                            importStatus = .checking

                            Task {
                                let localCheckStatus = await url.checkURLForImport ()
                                
                                await MainActor.run {
                                    checkedURL = url
                                    checkStatus = localCheckStatus
                                    importStatus = .checked
                                }
                            }
                        } // Button
                        .buttonStyle (.borderedProminent)
                        Spacer ()
                    }
                    .disabled (urlString.isEmpty)
                }
                .onChange (of: urlString) {
                    importStatus = .idle
                }
                
                Section ("Status") {

                    switch importStatus {
                    case .idle:
                        Text("Enter a URL and tap \"Check URL\".")
                            .foregroundStyle (.secondary)
                    case .checking:
                        HStack {
                            ProgressView ()
                            Text ("Checking URL...")
                        }
                    case .checked:
                        switch checkStatus {
                        case .valid (let audioType, let description):
                            Label ("URL is valid", systemImage: "checkmark.circle.fill" )
                                .foregroundStyle (.green)
                            
                            /*
                            LabeledContent ("Type") {
                                switch audioType {
                                case .audio:
                                    Text ("Audio")
                                case .zip:
                                    Text ("ZIP Archive")
                                case .playlist:
                                    Text ("Playlist")
                                }
                            }
                             */

                            Text (description)
                                .foregroundStyle (.secondary)
                            
                        case .failed (let message):
                            Label ("URL is invalid", systemImage: "xmark.circle.fill")
                                .foregroundStyle (.red)
                            
                            Text (message)
                                .foregroundStyle (.secondary)
                        case .none:
                            Label ("Check Status not set", systemImage: "xmark.circle.fill")
                                .foregroundStyle (.red)
                            
                        } // switch checkStatus
                    } // switch importStatus
                } // Section status
            } // Form
            .background (Color.white)
            .scrollContentBackground (.hidden)
            .navigationTitle ("Import from URL")
            .toolbar {
                ToolbarItem (placement: .cancellationAction) {
                    Button ("Cancel") {
                        dismiss ()
                    }
                }
                ToolbarItem (placement: .confirmationAction) {
                    Button ("Import") {
                        guard let url = URL (string: urlString) else {
                            return
                        }
                        
                        onImport (url)
                        dismiss ()
                    }
                    .disabled (!isDownloadAllowed ())
                }
            }
        } // NavigationStack
    }
    
    private func isDownloadAllowed () -> Bool {
        if importStatus != .checked { return false }
        guard let checkStatus else { return false }
        return checkStatus.isValid
    }
     
} // ImportURLView

