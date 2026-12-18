// SPDX-License-Identifier: Apache-2.0
// Store described in the area Foundation/NSUbiquitousKeyValueStore
// (docs/spec/Foundation/NSUbiquitousKeyValueStore.md), from
// https://developer.apple.com/documentation/foundation/nsubiquitouskeyvaluestore and the pages
// of its members.

import ObjectiveC
@_spi(NashiFoundation) import FoundationEssentials
internal import Synchronization

public let NSUbiquitousKeyValueStoreChangeReasonKey: String = "NSUbiquitousKeyValueStoreChangeReasonKey"
public let NSUbiquitousKeyValueStoreChangedKeysKey: String = "NSUbiquitousKeyValueStoreChangedKeysKey"

// docs/spec/Foundation/NSUbiquitousKeyValueStore.md U1 (value_ServerChange).
public var NSUbiquitousKeyValueStoreServerChange: Int {
    0
}

// docs/spec/Foundation/NSUbiquitousKeyValueStore.md U1 (value_InitialSyncChange).
public var NSUbiquitousKeyValueStoreInitialSyncChange: Int {
    1
}

// docs/spec/Foundation/NSUbiquitousKeyValueStore.md U1 (value_QuotaViolationChange).
public var NSUbiquitousKeyValueStoreQuotaViolationChange: Int {
    2
}

// docs/spec/Foundation/NSUbiquitousKeyValueStore.md U1 (value_AccountChange).
public var NSUbiquitousKeyValueStoreAccountChange: Int {
    3
}

// T1–T17 of the area memo describe the in-memory store and its entitlement gate.
private final class UbiquitousStoreContent: Sendable {
    let entitled: Bool
    struct Entry {
        let value: Any
        let size: Int
    }
    struct State {
        var entries: [String: Entry] = [:]
        var size = 0
    }
    let state = Mutex(State())

    init(entitlements: [String: Any]) {
        entitled = (entitlements["com.apple.developer.ubiquity-kvstore-identifier"] as? String)
            .map { !$0.isEmpty } ?? false
    }
}

@objc(NSUbiquitousKeyValueStore)
open class NSUbiquitousKeyValueStore: NSObject {
    private static let shared = UbiquitousStoreContent(entitlements: Bundle.main.entitlements)
    private nonisolated(unsafe) static let defaultStore = NSUbiquitousKeyValueStore()
    private let content: UbiquitousStoreContent

    public override init() {
        content = Self.shared
        super.init()
    }

    internal init(entitlements: [String: Any]) {
        content = UbiquitousStoreContent(entitlements: entitlements)
        super.init()
    }

    open class var `default`: NSUbiquitousKeyValueStore { defaultStore }

    public class var didChangeExternallyNotification: NSNotification.Name {
        NSNotification.Name("NSUbiquitousKeyValueStoreDidChangeExternallyNotification")
    }

    open var dictionaryRepresentation: [String: Any] {
        content.state.withLock { $0.entries.mapValues(\.value) }
    }

    open func object(forKey aKey: String) -> Any? {
        content.state.withLock { $0.entries[aKey]?.value }
    }

    open func string(forKey aKey: String) -> String? {
        let value = object(forKey: aKey)
        return (value as? String) ?? (value as? NSNumber)?.stringValue
    }

    open func array(forKey aKey: String) -> [Any]? {
        object(forKey: aKey) as? [Any]
    }

    open func dictionary(forKey aKey: String) -> [String: Any]? {
        object(forKey: aKey) as? [String: Any]
    }

    open func data(forKey aKey: String) -> Data? {
        object(forKey: aKey) as? Data
    }

    open func longLong(forKey aKey: String) -> Int64 {
        let value = object(forKey: aKey)
        if let number = value as? NSDecimalNumber {
            var decimal = number.decimalValue
            if decimal.isNaN {
                return NSNumber(value: number.doubleValue.rounded(.down)).int64Value
            }
            if decimal >= Decimal(Int64.max) { return .max }
            if decimal <= Decimal(Int64.min) { return .min }
            var rounded = Decimal()
            NSDecimalRound(&rounded, &decimal, 0, .down)
            return NSDecimalNumber(decimal: rounded).int64Value
        }
        if let number = value as? NSNumber {
            switch number.contents {
            case .integer(let integer): return integer
            case .unsigned(let integer): return Int64(clamping: integer)
            case .float, .double:
                return NSNumber(value: number.doubleValue.rounded(.down)).int64Value
            }
        }
        guard let text = value as? String else { return 0 }
        return Int64(text.drop(while: \.isWhitespace)) ?? 0
    }

    open func double(forKey aKey: String) -> Double {
        let value = object(forKey: aKey)
        if let number = value as? NSNumber { return number.doubleValue }
        return (value as? NSString)?.doubleValue ?? 0
    }

    open func bool(forKey aKey: String) -> Bool {
        let value = object(forKey: aKey)
        if let number = value as? NSNumber { return number.boolValue }
        guard let text = value as? String else { return false }
        let word = text.lowercased()
        return word == "true" || word == "yes" || word == "1"
    }

    open func set(_ anObject: Any?, forKey aKey: String) {
        update(anObject, forKey: aKey)
    }

    open func set(_ aString: String?, forKey aKey: String) {
        update(aString, forKey: aKey)
    }

    open func set(_ aData: Data?, forKey aKey: String) {
        update(aData, forKey: aKey)
    }

    open func set(_ anArray: [Any]?, forKey aKey: String) {
        update(anArray, forKey: aKey)
    }

    open func set(_ aDictionary: [String: Any]?, forKey aKey: String) {
        update(aDictionary, forKey: aKey)
    }

    open func set(_ value: Int64, forKey aKey: String) {
        update(NSNumber(value: value), forKey: aKey)
    }

    open func set(_ value: Double, forKey aKey: String) {
        update(NSNumber(value: value), forKey: aKey)
    }

    open func set(_ value: Bool, forKey aKey: String) {
        update(NSNumber(value: value), forKey: aKey)
    }

    open func removeObject(forKey aKey: String) {
        guard content.entitled else { return }
        let removed = content.state.withLock { state in
            let removed = state.entries.removeValue(forKey: aKey)
            state.size -= removed?.size ?? 0
            return removed
        }
        // Releasing a caller's object can reenter the store.
        withExtendedLifetime(removed) {}
    }

    open func synchronize() -> Bool { content.entitled }

    private func update(_ value: Any?, forKey key: String) {
        guard content.entitled else { return }
        precondition(key.utf16.count <= 128, "NSUbiquitousKeyValueStore key exceeds 128 UTF-16 code units")
        guard let value else {
            removeObject(forKey: key)
            return
        }
        var snapshot = PropertyListSnapshot(context: "NSUbiquitousKeyValueStore")
        let copied = snapshot.copy(value as AnyObject)
        let quota = 1_048_576
        var remaining = quota
        var sizes: [ObjectIdentifier: (object: AnyObject, size: Int)] = [:]
        let fits = Self.measure(copied as AnyObject, remaining: &remaining, sizes: &sizes)
        let (accepted, displaced) = content.state.withLock { state -> (Bool, UbiquitousStoreContent.Entry?) in
            guard fits else { return (false, nil) }
            let old = state.entries[key]
            let size = quota - remaining
            let newTotal = state.size - (old?.size ?? 0) + size
            guard (old != nil || state.entries.count < 1024), newTotal <= quota else { return (false, nil) }
            state.entries[key] = .init(value: copied, size: size)
            state.size = newTotal
            return (true, old)
        }
        // The old value's deinitializer must see the updated content with the lock released.
        withExtendedLifetime(displaced) {}
        if !accepted {
            NotificationCenter.default.post(name: Self.didChangeExternallyNotification, object: self,
                userInfo: [NSUbiquitousKeyValueStoreChangeReasonKey: NSNumber(value: NSUbiquitousKeyValueStoreQuotaViolationChange)])
        }
    }

    // T8 counts payload bytes, with only nested dictionary keys included.
    private static func measure(_ object: AnyObject, remaining: inout Int,
                                sizes: inout [ObjectIdentifier: (object: AnyObject, size: Int)]) -> Bool {
        let identity = ObjectIdentifier(object)
        if let entry = sizes[identity] {
            remaining -= entry.size
            return remaining >= 0
        }
        let before = remaining
        switch PropertyListKind(object) {
        case .array(let array):
            for value in objects(of: array) {
                guard measure(value, remaining: &remaining, sizes: &sizes) else { return false }
            }
        case .dictionary(let dictionary):
            for (key, value) in entries(of: dictionary) {
                remaining -= (key as! String).utf8.count
                guard remaining >= 0, measure(value, remaining: &remaining, sizes: &sizes) else { return false }
            }
        case .string(let string): remaining -= (string as String).utf8.count
        case .data(let data): remaining -= data.length
        case .boolean: remaining -= 1
        case .number, .date: remaining -= 8
        case .uid, .other: preconditionFailure("Expected a validated property-list snapshot")
        }
        guard remaining >= 0 else { return false }
        sizes[identity] = (object, before - remaining)
        return true
    }
}
