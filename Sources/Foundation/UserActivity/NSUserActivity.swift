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
    private var info: [AnyHashable: Any] = [:]
    private var webURL: URL?

    // Protect lifecycle state and delegate access across the caller and save queue.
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
            guard !invalidated else { return }
            if Self.currentActivity === self {
                clearPendingSaveFlag()
                return
            }
            Self.currentActivity?.clearPendingSaveFlag()
            Self.currentActivity = self
            switch saveState {
            case .requested: saveState = .pending
            case .pending: saveState = .clean
            case .clean: break
            }
            scheduleSave()
        }
    }

    @objc open func resignCurrent() {
        Self.lifecycleLock.withLock {
            guard Self.currentActivity === self else { return }
            Self.currentActivity = nil
        }
    }

    private func clearPendingSaveFlag() {
        if saveState == .pending {
            saveState = .clean
        }
    }

    @objc open func invalidate() {
        Self.lifecycleLock.withLock {
            invalidated = true
            clearPendingSaveFlag()
            if Self.currentActivity === self { Self.currentActivity = nil }
        }
    }

    @objc open var needsSave: Bool {
        get { Self.lifecycleLock.withLock { saveState != .clean } }
        set { Self.lifecycleLock.withLock { saveState = newValue ? .requested : .clean } }
    }

    @objc open var supportsContinuationStreams = false

    private struct Save: @unchecked Sendable {
        weak var activity: NSUserActivity?

        func deliver() {
            activity?.deliverSave()
        }
    }

    // Each transition to current queues a save that survives resignation and invalidation.
    private func scheduleSave() {
        let save = Save(activity: self)
        RunLoop.main.perform {
            NSUserActivity.saveQueue.async { save.deliver() }
        }
    }

    private func deliverSave() {
        let delegate = Self.lifecycleLock.withLock {
            saveState = .clean
            return storedDelegate
        }
        delegate?.userActivityWillSave?(self)
    }
}
