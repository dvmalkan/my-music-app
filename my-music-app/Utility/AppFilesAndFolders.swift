//
//  AppFilesAndFolders.swift
//  my-music-app
//
//  Created by Deepak Malkan on 3/14/26.
//

import Foundation

// AppFilesAndFolders class provides a set of folder and file URLs that are created and managed by the App.
// Access to the URLs should go through this one central place to efficiently manage access and any future changes, should they be required.
final class AppFilesAndFolders {
    
    static let shared = AppFilesAndFolders ()
    
    private let fileManager = FileManager.default
    
    private init () {
        createRequiredFolders ()
    }
    
    // MARK: - Base Folders
    
    lazy var documentFolderURL: URL = {
        fileManager.urls (for: .documentDirectory, in: .userDomainMask)[0]
    } ()
    
    lazy var libraryFolderURL: URL = {
        fileManager.urls (for: .libraryDirectory, in: .userDomainMask)[0]
    } ()
    
    lazy var applicationSupportFolderURL: URL = {
        fileManager.urls (for: .applicationSupportDirectory, in: .userDomainMask)[0]
    } ()
    
    // Defined, should we need to cache data
    lazy var cachesFolderURL: URL = {
        fileManager.urls (for: .cachesDirectory, in: .userDomainMask)[0]
    } ()
    
    // MARK: - App Specific Directories
    
    lazy var audioFolderURL: URL = {
        documentFolderURL.appendingPathComponent ("Audio", isDirectory: true)
    }()
    
    lazy var databaseFolderURL: URL = {
        applicationSupportFolderURL.appendingPathComponent ("Database", isDirectory: true)
    } ()
    
    lazy var logFolderURL: URL = {
        applicationSupportFolderURL.appendingPathComponent ("Logs", isDirectory: true)
    } ()
    
    // MARK: - Files
    
    var sqliteDBURL: URL {
        databaseFolderURL.appendingPathComponent ("yoplay.sqlite")
    }
    
    var logFileURL: URL {
        // Use .txt extension, so that any text editor can open it.
        logFolderURL.appendingPathComponent ("yoplay.log.txt")
    }
    
    // MARK: - Setup
    
    private func createRequiredFolders () {
        
        let folders = [
            audioFolderURL,
            databaseFolderURL,
            logFolderURL
        ]
        
        for folder in folders {
            if !fileManager.fileExists (atPath: folder.path) {
                try? fileManager.createDirectory (at: folder, withIntermediateDirectories: true)
            }
        }
    }
}

// This function is to be called only if the location of the sqlite file changes, which should be seldom.
// It was required once when we incorrectly placed the sqlite file in Documents folder. The right location is the
// 'application support' folder.
// If the location changes after a public release, we will need to very carefully review the old & new locations.
func migrateDatabaseLocationIfNeeded () {
    
    let fileManager = FileManager.default
    
    let docs = fileManager.urls (for: .documentDirectory, in: .userDomainMask)[0]
    let oldDB = docs.appendingPathComponent ("yoplay.sqlite")
    let newDB = AppFilesAndFolders.shared.sqliteDBURL

    print ("newDB = \(newDB)")
    
    // If old DB doesn't exist, nothing to migrate
    if !fileManager.fileExists (atPath: oldDB.path) {
        return
    }
    
    // If new DB already exists, then delete it
    if fileManager.fileExists (atPath:newDB.path) {
        try! fileManager.removeItem(at: newDB)
    }
    
    do {
        // Ensure Application Support/Database exists
        try fileManager.createDirectory (at: AppFilesAndFolders.shared.databaseFolderURL, withIntermediateDirectories: true)
        
        try moveSQLiteGroup (from: oldDB, to: newDB)
        
        print ("Database migrated to Application Support")
        
    } catch {
        print ("Database migration failed:", error)
    }
}
    
func moveSQLiteGroup (from oldURL: URL, to newURL: URL) throws {
    
    let fm = FileManager.default
    
    let files = [
        oldURL,
        oldURL.appendingPathExtension("-wal"),
        oldURL.appendingPathExtension("-shm")
    ]
    
    for file in files {
        
        if fm.fileExists (atPath: file.path) {
            
            let dest = newURL.deletingLastPathComponent ()
                .appendingPathComponent (file.lastPathComponent)
            
            try fm.moveItem (at: file, to: dest)
        }
    }
}
