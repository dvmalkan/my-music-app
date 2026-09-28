//
//  FeatureManager.swift
//  my-music-app
//
//  Created by Deepak Malkan on 11/21/25.
//

import Foundation

fileprivate let ONE_DAY: TimeInterval = 24 * 60 * 60

enum SubscriptionLevel {
    case trial
    case free
    case pro
}

final class SubscriptionManager {

    private let userDefaults: UserDefaults = .standard

    private let firstLaunchDateKey = "APP_FIRST_LAUNCH_DATE"

    private let trialDuration: TimeInterval = 30 * ONE_DAY
    // private let trialDuration: TimeInterval = 0 * ONE_DAY

    init () {
        // For a development build, we always reset firstLaunchDate, thus effectively resetting the beta period.
        if isDevelopmentBuild || userDefaults.object (forKey: firstLaunchDateKey) == nil {
            let today = Date ()
            userDefaults.set (today, forKey: firstLaunchDateKey)
        }
    }
    
    var isDevelopmentBuild: Bool {
#if DEBUG
        return true
#else
        guard let receiptURL = Bundle.main.appStoreReceiptURL else {
            return false
        }

        return receiptURL.lastPathComponent == "sandboxReceipt"
#endif
    }

    var level: SubscriptionLevel {
        if isPro {
            return .pro
        }

        if isTrialActive {
            return .trial
        }

        return .free
    }

    var isPro: Bool {
        // TBD - requires Storekit implementation
        return false
    }
    
    var isTrialActive: Bool {
        guard let firstLaunchDate else {
            return false
        }

        let today = Date ()
        let daysSinceFirstLaunch = today.timeIntervalSince (firstLaunchDate)
        return daysSinceFirstLaunch < trialDuration
    }

    var firstLaunchDate: Date? {
        userDefaults.object (forKey: firstLaunchDateKey) as? Date
    }

    var hasFullAccess: Bool {
        level == .trial || level == .pro
    }
    
    var trialDaysRemaining: Int {
        guard let firstLaunchDate else {
            return 0
        }

        let today = Date ()
        let daysSinceFirstLaunch = today.timeIntervalSince (firstLaunchDate)
        let remaining = trialDuration - daysSinceFirstLaunch

        return max (0, Int (ceil (remaining / (ONE_DAY))))
    }
} // SubscriptionManager
