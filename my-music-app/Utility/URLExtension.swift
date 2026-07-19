//
//  URLExtension.swift
//  my-music-app
//
//  Created by Deepak Malkan on 7/18/26.
//
import Foundation

extension URL {
    enum AudioType {
        case audio
        // case zip         .. TBD Future
        // case playlist    .. TBD Future
    }

    enum CheckStatus {
        case valid (type: AudioType, description: String)
        case failed (String)
        
        var isValid: Bool {
            if case .valid = self {
                return true
            }
            return false
        }
    }

    private func checkAudioType (mimeType: String?) -> CheckStatus {

        switch self.pathExtension.lowercased () {

        case "mp3", "m4a", "aac",
             "wav", "flac", "alac", "aiff":
            return .valid (type: .audio, description: "Audio file")
            
            /* TBD Future
        case "zip":
            return .zip

        case "m3u", "m3u8":
            return .playlist
             */

        default:
            break
        }

        guard let mimeType else { return .failed ("Server did not specify type of content") }
        
        if mimeType.starts (with: "audio/") {
            return .valid (type: .audio, description: "Audio file")
        }

        switch mimeType {
            
            /* TBD Future
             case "application/zip":
             return .valid (type: .zip, description: "Zip file")
             
             case "application/vnd.apple.mpegurl", "audio/x-mpegurl":
             return .valid (type: .playlist, description: "Playlist")
             */
            
        case "text/html":
            return .failed ("This URL points to a web page, not a downloadable file. Please use a direct download link.")
            
        case "text/plain":
            return .failed ("This URL points to a text file, not an audio file.")
            
        case "application/json":
            return .failed ("This URL returns JSON, probably from a web API, not an audio file.")
            
        default:
            return .failed ("Unsupported content type: \(mimeType)"
            )
        }
    }
    
    // This check is very specific to the requirement of ImportURLView.
    // Its main purpose is to check if the URL is an audio file (or is a file that has or points to one or more audio files) that can
    // be imported.
    func checkURLForImport () async -> CheckStatus {
        
        do {
            var request = URLRequest (url: self)
            request.httpMethod = "HEAD"
            
            let (_, response) = try await URLSession.shared.data (for: request)
            
            guard let http = response as? HTTPURLResponse else {
                return .failed ("No Server Response")
            }
            
            switch http.statusCode {

            case 200:
                break

            case 401:
                return .failed ("Authentication is required.")

            case 403:
                return .failed ("Access to this file is forbidden.")

            case 404:
                return .failed ("The file could not be found.")

            default:
                return .failed ("Server returned HTTP status code: \(http.statusCode).")
            }
            
            let checkStatus = self.checkAudioType (mimeType: response.mimeType)
            
            return checkStatus
        } catch {
            return .failed (error.localizedDescription)
        }
    }
}
    
