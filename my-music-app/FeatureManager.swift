//
//  FeatureManager.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/21/25.
//

import Foundation
import StoreKit

enum Feature: String, CaseIterable {
    case unlimitedPlaylists
}

final class FeatureManager {
    
    static let shared = FeatureManager ()
    private init() {}
    
    private let userDefaults = UserDefaults.standard
    private let YO_PLAY_PRO_KEY_STRING = "YO_PLAY_PRO_KEY"

    // MARK: - Public API
    
    /// Check if a feature is enabled
    func isEnabled (feature: Feature) -> Bool {
        // If user has purchased Pro, all features unlocked
        if isProPurchased () {
            return true
        }
        
        // Return default free tier values
        switch feature {
        case .unlimitedPlaylists: return false
        }
    }
    
    /// Unlock Pro features locally (after successful purchase)
    func unlockProFeatures () {
        userDefaults.set (true, forKey: YO_PLAY_PRO_KEY_STRING)
        // Optionally set individual flags
        Feature.allCases.forEach { userDefaults.set (true, forKey: $0.rawValue) }
    }
    
    /// Check if Pro has been purchased
    func isProPurchased () -> Bool {
        // Check local flag first
        if userDefaults.bool (forKey: YO_PLAY_PRO_KEY_STRING) {
            return true
        }
        
        return false
        
        /*
        // Validate App Store receipt
        do {
            let result = try await AppStore.sync ()
            // Check purchased product identifiers
            let hasPro = result.contains { $0.id == "com.myapp.pro" && $0.isPurchased }
            if hasPro { unlockProFeatures() }
            return hasPro
        } catch {
            AppLog.info ("Receipt validation failed: \(error)")
            return false
        }
         */
    }
    
    /// Reset Pro (for testing)
    func resetProFeatures() {
        userDefaults.set(false, forKey: YO_PLAY_PRO_KEY_STRING)
        Feature.allCases.forEach { userDefaults.set(false, forKey: $0.rawValue) }
    }
}
