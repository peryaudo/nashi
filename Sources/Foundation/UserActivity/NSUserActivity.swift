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

public var NSUserActivityTypeBrowsingWeb: String {
    "NSUserActivityTypeBrowsingWeb"
}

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
    private var info: [AnyHashable: Any] = [:]
    private var webURL: URL?

    // Currentness and pending saves share a lock with the worker delivering willSave.
    private static let lifecycleLock = NSLock()
    nonisolated(unsafe) private static weak var currentActivity: NSUserActivity?
    private static let saveQueue = DispatchQueue(label: "org.nashi.NSUserActivity.save")
    private var invalidated = false
    private var dirty = true
    private var activation: UInt64 = 0
    private var pendingSaves: Set<UInt64> = []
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
    @objc open var title: String?
    @objc open var keywords: Set<String> = []
    @objc open var persistentIdentifier: NSUserActivityPersistentIdentifier?
    @objc open var isEligibleForHandoff = true
    @objc open var isEligibleForSearch = false
    @objc open var isEligibleForPublicIndexing = false
    @objc open var isEligibleForPrediction = false
    @objc open var expirationDate: Date?
    @objc open var targetContentIdentifier: String?

    @objc open var webpageURL: URL? {
        get { webURL }
        set {
            if let newValue {
                let scheme = newValue.scheme?.lowercased()
                precondition(scheme == "http" || scheme == "https", "NSUserActivity webpageURL requires HTTP or HTTPS")
            }
            webURL = newValue
        }
    }

    @objc open var referrerURL: URL?

    @objc open var userInfo: [AnyHashable: Any]? {
        get { info }
        set {
            let entries = newValue ?? [:]
            Self.validateUserInfo(entries)
            info = entries
        }
    }

    @objc(addUserInfoEntriesFromDictionary:)
    open func addUserInfoEntries(from otherDictionary: [AnyHashable: Any]) {
        Self.validateUserInfo(otherDictionary)
        for (key, value) in otherDictionary {
            // NSNumber supplies the canonical numeric key while preserving Swift lookup.
            let mergedKey = (key.base as? NSNumber).map(AnyHashable.init) ?? key
            info[mergedKey] = value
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

    @objc open var requiredUserInfoKeys: Set<String>?

    @objc open func becomeCurrent() {
        Self.lifecycleLock.withLock {
            guard !invalidated, Self.currentActivity !== self else { return }
            Self.currentActivity = self
            activation &+= 1
            scheduleSaveIfNeeded()
        }
    }

    @objc open func resignCurrent() {
        Self.lifecycleLock.withLock {
            if Self.currentActivity === self { Self.currentActivity = nil }
        }
    }

    @objc open func invalidate() {
        Self.lifecycleLock.withLock {
            invalidated = true
            pendingSaves.removeAll()
            if Self.currentActivity === self { Self.currentActivity = nil }
        }
    }

    @objc open var needsSave: Bool {
        get { Self.lifecycleLock.withLock { dirty } }
        set {
            Self.lifecycleLock.withLock {
                dirty = newValue
                if !newValue { pendingSaves.removeAll() }
                if Self.currentActivity === self { scheduleSaveIfNeeded() }
            }
        }
    }

    @objc open var supportsContinuationStreams = false

    private struct Save: @unchecked Sendable {
        weak var activity: NSUserActivity?
        let activation: UInt64

        func deliver() {
            activity?.deliverSave(for: activation)
        }
    }

    // Called with lifecycleLock held. A save queued by an activation can finish after resignation.
    private func scheduleSaveIfNeeded() {
        guard dirty, pendingSaves.insert(activation).inserted else { return }
        let save = Save(activity: self, activation: activation)
        RunLoop.main.perform {
            NSUserActivity.saveQueue.async { save.deliver() }
        }
    }

    private func deliverSave(for activation: UInt64) {
        let delegate = Self.lifecycleLock.withLock {
            guard pendingSaves.remove(activation) != nil else { return nil as (any NSUserActivityDelegate)? }
            dirty = !pendingSaves.isEmpty
            return storedDelegate
        }
        delegate?.userActivityWillSave?(self)
    }
}
