// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/NSUserActivity (docs/spec/Foundation/NSUserActivity.md),
// from https://developer.apple.com/documentation/foundation/nsuseractivity,
// https://developer.apple.com/documentation/foundation/nsuseractivitydelegate and the pages of
// their members. The Objective-C selectors are the ones those pages give for Objective-C.

import ObjectiveC
import Dispatch
import FoundationEssentials
internal import NashiRuntime

public typealias NSUserActivityPersistentIdentifier = String

public let NSUserActivityTypeBrowsingWeb: String = "NSUserActivityTypeBrowsingWeb"

@objc public protocol NSUserActivityDelegate: NSObjectProtocol {
    @objc(userActivityWillSave:)
    optional func userActivityWillSave(_ userActivity: NSUserActivity)

    @objc(userActivityWasContinued:)
    optional func userActivityWasContinued(_ userActivity: NSUserActivity)

    @objc(userActivity:didReceiveInputStream:outputStream:)
    optional func userActivity(_ userActivity: NSUserActivity, didReceive inputStream: InputStream, outputStream: OutputStream)
}

@objc(NSUserActivity)
open class NSUserActivity: NSObject {
    private let storedActivityType: String
    private final class UserInfo {
        let entries: [AnyHashable: Any]

        init(_ entries: [AnyHashable: Any]) {
            self.entries = entries
        }
    }

    private var info = UserInfo([:])
    private var webURL: URL?

    // Protect mutable activity state across the caller and save queue.
    private static let lifecycleLock = NSLock()
    nonisolated(unsafe) private static weak var currentActivity: NSUserActivity?
    private static let saveQueue = DispatchQueue(label: "org.nashi.NSUserActivity.save")
    private var invalidated = false
    private enum SaveState {
        case pending
        case clean
        case requested
    }

    private var saveState = SaveState.requested
    private var queuedSaves = 0
    private weak var storedDelegate: (any NSUserActivityDelegate)?

    @objc(initWithActivityType:)
    public init(activityType: String) {
        precondition(!activityType.isEmpty, "NSUserActivity requires a nonempty activity type")
        storedActivityType = activityType
        super.init()
    }

    @available(iOS, introduced: 8.0, deprecated: 10.0)
    public convenience override init() {
        nashiUnimplemented("NSUserActivity.init()")
    }

    @objc open var delegate: (any NSUserActivityDelegate)? {
        get { Self.lifecycleLock.withLock { storedDelegate } }
        set { Self.lifecycleLock.withLock { storedDelegate = newValue } }
    }

    @objc open var activityType: String { storedActivityType }

    private func replaceValue<Value>(at keyPath: ReferenceWritableKeyPath<NSUserActivity, Value>, with value: Value) {
        let previous = Self.lifecycleLock.withLock {
            let previous = self[keyPath: keyPath]
            self[keyPath: keyPath] = value
            return previous
        }
        withExtendedLifetime(previous) {}
    }

    private var storedTitle: String?
    @objc open var title: String? {
        get { Self.lifecycleLock.withLock { storedTitle } }
        set { replaceValue(at: \.storedTitle, with: newValue) }
    }

    private var storedKeywords: Set<String> = []
    @objc open var keywords: Set<String> {
        get { Self.lifecycleLock.withLock { storedKeywords } }
        set { replaceValue(at: \.storedKeywords, with: newValue) }
    }

    private var storedPersistentIdentifier: NSUserActivityPersistentIdentifier?
    @objc open var persistentIdentifier: NSUserActivityPersistentIdentifier? {
        get { Self.lifecycleLock.withLock { storedPersistentIdentifier } }
        set { replaceValue(at: \.storedPersistentIdentifier, with: newValue) }
    }

    private var storedIsEligibleForHandoff: Bool = true
    @objc open var isEligibleForHandoff: Bool {
        get { Self.lifecycleLock.withLock { storedIsEligibleForHandoff } }
        set { Self.lifecycleLock.withLock { storedIsEligibleForHandoff = newValue } }
    }

    private var storedIsEligibleForSearch: Bool = false
    @objc open var isEligibleForSearch: Bool {
        get { Self.lifecycleLock.withLock { storedIsEligibleForSearch } }
        set { Self.lifecycleLock.withLock { storedIsEligibleForSearch = newValue } }
    }

    private var storedIsEligibleForPublicIndexing: Bool = false
    @objc open var isEligibleForPublicIndexing: Bool {
        get { Self.lifecycleLock.withLock { storedIsEligibleForPublicIndexing } }
        set { Self.lifecycleLock.withLock { storedIsEligibleForPublicIndexing = newValue } }
    }

    private var storedIsEligibleForPrediction: Bool = false
    @objc open var isEligibleForPrediction: Bool {
        get { Self.lifecycleLock.withLock { storedIsEligibleForPrediction } }
        set { Self.lifecycleLock.withLock { storedIsEligibleForPrediction = newValue } }
    }

    private var storedExpirationDate: Date?
    @objc open var expirationDate: Date? {
        get { Self.lifecycleLock.withLock { storedExpirationDate } }
        set { Self.lifecycleLock.withLock { storedExpirationDate = newValue } }
    }

    private var storedTargetContentIdentifier: String?
    @objc open var targetContentIdentifier: String? {
        get { Self.lifecycleLock.withLock { storedTargetContentIdentifier } }
        set { replaceValue(at: \.storedTargetContentIdentifier, with: newValue) }
    }

    @objc open var webpageURL: URL? {
        get { Self.lifecycleLock.withLock { webURL } }
        set {
            if let newValue {
                let scheme = newValue.scheme?.lowercased()
                precondition(scheme == "http" || scheme == "https", "NSUserActivity webpageURL requires HTTP or HTTPS")
            }
            replaceValue(at: \.webURL, with: newValue)
        }
    }

    private var storedReferrerURL: URL?
    @objc open var referrerURL: URL? {
        get { Self.lifecycleLock.withLock { storedReferrerURL } }
        set { replaceValue(at: \.storedReferrerURL, with: newValue) }
    }

    @objc open var userInfo: [AnyHashable: Any]? {
        get { Self.lifecycleLock.withLock { info.entries } }
        set {
            let entries = newValue ?? [:]
            Self.validateUserInfo(entries)
            let previous = Self.lifecycleLock.withLock {
                let previous = info
                info = UserInfo(entries)
                return previous
            }
            withExtendedLifetime(previous) {}
        }
    }

    @objc(addUserInfoEntriesFromDictionary:)
    open func addUserInfoEntries(from otherDictionary: [AnyHashable: Any]) {
        Self.validateUserInfo(otherDictionary)
        while true {
            let previous = Self.lifecycleLock.withLock { info }
            var entries = previous.entries
            for (key, value) in otherDictionary {
                // NSNumber supplies the canonical numeric key while preserving Swift lookup.
                let mergedKey = (key.base as? NSNumber).map(AnyHashable.init) ?? key
                entries[mergedKey] = value
            }
            // Hashing keys can call caller code. Publish only if the snapshot is still current.
            let committed = Self.lifecycleLock.withLock {
                guard info === previous else { return false }
                info = UserInfo(entries)
                return true
            }
            withExtendedLifetime(previous) {}
            if committed { return }
        }
    }

    private static func validateUserInfo(_ entries: [AnyHashable: Any]) {
        for value in entries.values {
            // Bridge the direct value to check its kind. Container contents are retained.
            switch value as AnyObject {
            case is NSArray, is NSData, is NSDate, is NSDictionary, is NSNull,
                 is NSNumber, is NSSet, is NSString, is NSURL:
                break
            default:
                preconditionFailure("Unsupported NSUserActivity userInfo value")
            }
        }
    }

    private var storedRequiredUserInfoKeys: Set<String>?
    @objc open var requiredUserInfoKeys: Set<String>? {
        get { Self.lifecycleLock.withLock { storedRequiredUserInfoKeys } }
        set { replaceValue(at: \.storedRequiredUserInfoKeys, with: newValue) }
    }

    @objc open func becomeCurrent() {
        let previous = Self.lifecycleLock.withLock { () -> NSUserActivity? in
            guard !invalidated else { return nil }
            let current = Self.currentActivity
            if current === self {
                clearPendingSaveFlag()
                return current
            }
            current?.clearPendingSaveFlag()
            Self.currentActivity = self
            switch saveState {
            case .requested: saveState = .pending
            case .pending: saveState = .clean
            case .clean: break
            }
            scheduleSave()
            return current
        }
        withExtendedLifetime(previous) {}
    }

    @objc open func resignCurrent() {
        let previous = Self.lifecycleLock.withLock {
            let current = Self.currentActivity
            if current === self { Self.currentActivity = nil }
            return current
        }
        withExtendedLifetime(previous) {}
    }

    private func clearPendingSaveFlag() {
        if saveState == .pending {
            saveState = .clean
        }
    }

    @objc open func invalidate() {
        let previous = Self.lifecycleLock.withLock {
            let current = Self.currentActivity
            invalidated = true
            clearPendingSaveFlag()
            if current === self { Self.currentActivity = nil }
            return current
        }
        withExtendedLifetime(previous) {}
    }

    @objc open var needsSave: Bool {
        get { Self.lifecycleLock.withLock { saveState != .clean } }
        set {
            Self.lifecycleLock.withLock {
                if newValue {
                    saveState = queuedSaves == 0 ? .requested : .pending
                } else {
                    saveState = .clean
                }
            }
        }
    }

    private var storedSupportsContinuationStreams: Bool = false
    @objc open var supportsContinuationStreams: Bool {
        get { Self.lifecycleLock.withLock { storedSupportsContinuationStreams } }
        set { Self.lifecycleLock.withLock { storedSupportsContinuationStreams = newValue } }
    }

    private struct Save: @unchecked Sendable {
        weak var activity: NSUserActivity?

        func deliver() {
            activity?.deliverSave()
        }
    }

    // Each transition to current queues a save that survives resignation and invalidation.
    private func scheduleSave() {
        queuedSaves += 1
        let save = Save(activity: self)
        RunLoop.main.perform {
            NSUserActivity.saveQueue.async { save.deliver() }
        }
    }

    private func deliverSave() {
        let delegate = Self.lifecycleLock.withLock {
            queuedSaves -= 1
            saveState = .clean
            return storedDelegate
        }
        delegate?.userActivityWillSave?(self)
    }
}
