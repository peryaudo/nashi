// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/NSUbiquitousKeyValueStore
// (docs/spec/Foundation/NSUbiquitousKeyValueStore.md), from
// https://developer.apple.com/documentation/foundation/nsubiquitouskeyvaluestore and the pages
// of its members.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public let NSUbiquitousKeyValueStoreChangeReasonKey: String = { nashiUnimplemented("NSUbiquitousKeyValueStoreChangeReasonKey") }()
public let NSUbiquitousKeyValueStoreChangedKeysKey: String = { nashiUnimplemented("NSUbiquitousKeyValueStoreChangedKeysKey") }()

public var NSUbiquitousKeyValueStoreServerChange: Int {
    nashiUnimplemented("NSUbiquitousKeyValueStoreServerChange")
}

public var NSUbiquitousKeyValueStoreInitialSyncChange: Int {
    nashiUnimplemented("NSUbiquitousKeyValueStoreInitialSyncChange")
}

public var NSUbiquitousKeyValueStoreQuotaViolationChange: Int {
    nashiUnimplemented("NSUbiquitousKeyValueStoreQuotaViolationChange")
}

public var NSUbiquitousKeyValueStoreAccountChange: Int {
    nashiUnimplemented("NSUbiquitousKeyValueStoreAccountChange")
}

@objc(NSUbiquitousKeyValueStore)
open class NSUbiquitousKeyValueStore: NSObject {
    open class var `default`: NSUbiquitousKeyValueStore {
        nashiUnimplemented("NSUbiquitousKeyValueStore.default")
    }

    public class var didChangeExternallyNotification: NSNotification.Name {
        nashiUnimplemented("NSUbiquitousKeyValueStore.didChangeExternallyNotification")
    }

    open var dictionaryRepresentation: [String: Any] {
        nashiUnimplemented("NSUbiquitousKeyValueStore.dictionaryRepresentation")
    }

    open func object(forKey aKey: String) -> Any? {
        nashiUnimplemented("NSUbiquitousKeyValueStore.object(forKey:)")
    }

    open func string(forKey aKey: String) -> String? {
        nashiUnimplemented("NSUbiquitousKeyValueStore.string(forKey:)")
    }

    open func array(forKey aKey: String) -> [Any]? {
        nashiUnimplemented("NSUbiquitousKeyValueStore.array(forKey:)")
    }

    open func dictionary(forKey aKey: String) -> [String: Any]? {
        nashiUnimplemented("NSUbiquitousKeyValueStore.dictionary(forKey:)")
    }

    open func data(forKey aKey: String) -> Data? {
        nashiUnimplemented("NSUbiquitousKeyValueStore.data(forKey:)")
    }

    open func longLong(forKey aKey: String) -> Int64 {
        nashiUnimplemented("NSUbiquitousKeyValueStore.longLong(forKey:)")
    }

    open func double(forKey aKey: String) -> Double {
        nashiUnimplemented("NSUbiquitousKeyValueStore.double(forKey:)")
    }

    open func bool(forKey aKey: String) -> Bool {
        nashiUnimplemented("NSUbiquitousKeyValueStore.bool(forKey:)")
    }

    open func set(_ anObject: Any?, forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.set(_:forKey:)")
    }

    open func set(_ aString: String?, forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.set(_:forKey:)")
    }

    open func set(_ aData: Data?, forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.set(_:forKey:)")
    }

    open func set(_ anArray: [Any]?, forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.set(_:forKey:)")
    }

    open func set(_ aDictionary: [String: Any]?, forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.set(_:forKey:)")
    }

    open func set(_ value: Int64, forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.set(_:forKey:)")
    }

    open func set(_ value: Double, forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.set(_:forKey:)")
    }

    open func set(_ value: Bool, forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.set(_:forKey:)")
    }

    open func removeObject(forKey aKey: String) {
        nashiUnimplemented("NSUbiquitousKeyValueStore.removeObject(forKey:)")
    }

    open func synchronize() -> Bool {
        nashiUnimplemented("NSUbiquitousKeyValueStore.synchronize()")
    }
}
