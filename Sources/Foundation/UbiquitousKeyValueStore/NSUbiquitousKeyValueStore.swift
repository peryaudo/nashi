// SPDX-License-Identifier: Apache-2.0
// The account-less, unentitled store described in the area Foundation/NSUbiquitousKeyValueStore
// (docs/spec/Foundation/NSUbiquitousKeyValueStore.md), from
// https://developer.apple.com/documentation/foundation/nsubiquitouskeyvaluestore and the pages
// of its members.

import ObjectiveC
import FoundationEssentials

public let NSUbiquitousKeyValueStoreChangeReasonKey: String = "NSUbiquitousKeyValueStoreChangeReasonKey"
public let NSUbiquitousKeyValueStoreChangedKeysKey: String = "NSUbiquitousKeyValueStoreChangedKeysKey"

public var NSUbiquitousKeyValueStoreServerChange: Int {
    0
}

public var NSUbiquitousKeyValueStoreInitialSyncChange: Int {
    1
}

public var NSUbiquitousKeyValueStoreQuotaViolationChange: Int {
    2
}

public var NSUbiquitousKeyValueStoreAccountChange: Int {
    3
}

// The target has no iCloud entitlement or account. The simulator in this
// configuration accepts writes without retaining anything, even for a newly
// initialized store. Reads therefore always have missing-key semantics,
// synchronization fails, and no external-change notification is generated.
// See the oracle observations in docs/spec/Foundation/NSUbiquitousKeyValueStore.md.
@objc(NSUbiquitousKeyValueStore)
open class NSUbiquitousKeyValueStore: NSObject {
    private nonisolated(unsafe) static let defaultStore = NSUbiquitousKeyValueStore()

    open class var `default`: NSUbiquitousKeyValueStore {
        defaultStore
    }

    public class var didChangeExternallyNotification: NSNotification.Name {
        NSNotification.Name("NSUbiquitousKeyValueStoreDidChangeExternallyNotification")
    }

    open var dictionaryRepresentation: [String: Any] {
        [:]
    }

    open func object(forKey aKey: String) -> Any? {
        nil
    }

    open func string(forKey aKey: String) -> String? {
        nil
    }

    open func array(forKey aKey: String) -> [Any]? {
        nil
    }

    open func dictionary(forKey aKey: String) -> [String: Any]? {
        nil
    }

    open func data(forKey aKey: String) -> Data? {
        nil
    }

    open func longLong(forKey aKey: String) -> Int64 {
        0
    }

    open func double(forKey aKey: String) -> Double {
        0
    }

    open func bool(forKey aKey: String) -> Bool {
        false
    }

    open func set(_ anObject: Any?, forKey aKey: String) {
        // There is no writable store in this configuration.
    }

    open func set(_ aString: String?, forKey aKey: String) {
        // There is no writable store in this configuration.
    }

    open func set(_ aData: Data?, forKey aKey: String) {
        // There is no writable store in this configuration.
    }

    open func set(_ anArray: [Any]?, forKey aKey: String) {
        // There is no writable store in this configuration.
    }

    open func set(_ aDictionary: [String: Any]?, forKey aKey: String) {
        // There is no writable store in this configuration.
    }

    open func set(_ value: Int64, forKey aKey: String) {
        // There is no writable store in this configuration.
    }

    open func set(_ value: Double, forKey aKey: String) {
        // There is no writable store in this configuration.
    }

    open func set(_ value: Bool, forKey aKey: String) {
        // There is no writable store in this configuration.
    }

    open func removeObject(forKey aKey: String) {
        // There is no stored value to remove.
    }

    open func synchronize() -> Bool {
        false
    }
}
