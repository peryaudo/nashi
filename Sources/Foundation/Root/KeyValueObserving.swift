// SPDX-License-Identifier: Apache-2.0
// The Swift part of key-value observing (docs/spec/Foundation/KVO.md). The shape of `_KeyValueCodingAndObserving`, `NSKeyValueObservation` and
// `NSKeyValueObservedChange` follows the Swift overlay in Apple's swift repository [OSS] of the
// memo; the declarations follow the reference pages.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials
internal import NashiRuntime

extension NSKeyValueChangeKey {
    public static var indexesKey: NSKeyValueChangeKey { NSKeyValueChangeKey(rawValue: "indexes") }
    public static var kindKey: NSKeyValueChangeKey { NSKeyValueChangeKey(rawValue: "kind") }
    public static var newKey: NSKeyValueChangeKey { NSKeyValueChangeKey(rawValue: "new") }
    public static var notificationIsPriorKey: NSKeyValueChangeKey {
        NSKeyValueChangeKey(rawValue: "notificationIsPrior")
    }
    public static var oldKey: NSKeyValueChangeKey { NSKeyValueChangeKey(rawValue: "old") }
}

extension NSObject {
    public func willChange(_ changeKind: NSKeyValueChange, valuesAt indexes: IndexSet, forKey key: String) {
        beginKVO(self, key as NSString, changeKind.rawValue, NSIndexSet(indexSet: indexes), 0, nil)
    }

    public func didChange(_ changeKind: NSKeyValueChange, valuesAt indexes: IndexSet, forKey key: String) {
        endKVO(self, key as NSString)
    }
}

public protocol _KeyValueCodingAndObserving {}

extension NSObject: _KeyValueCodingAndObserving {}

public struct NSKeyValueObservedChange<Value> {
    public typealias Kind = NSKeyValueChange
    public let kind: Kind
    public let newValue: Value?
    public let oldValue: Value?
    public let indexes: IndexSet?
    public let isPrior: Bool
}

extension NSKeyValueObservedChange: @unchecked Sendable {}

public protocol NSKeyValueObservingCustomization: NSObjectProtocol {
    static func keyPathsAffectingValue(for key: AnyKeyPath) -> Set<AnyKeyPath>
    static func automaticallyNotifiesObservers(for key: AnyKeyPath) -> Bool
}

@objc(_NSKeyValueObservation)
public class NSKeyValueObservation: NSObject {
    private let observer: KeyPathObserver
    private var registration: KVORegistration?

    fileprivate init(observer: KeyPathObserver) {
        self.observer = observer
        super.init()
    }

    fileprivate func start(_ root: NSObject, path: String, options: NSKeyValueObservingOptions,
                           automatic: Bool?, dependencies: [String]) {
        registration = addKVO(root, observer, path, options, nil, automatic: automatic, dependencies: dependencies)
    }

    deinit {
        if let registration { removeKVO(registration) }
    }

    @objc public func invalidate() {
        if let registration { removeKVO(registration) }
    }
}

extension NSKeyValueObservation: @unchecked Sendable {}

private final class KeyPathObserver: NSObject {
    let handler: (Any, [NSKeyValueChangeKey: Any]) -> Void

    init(_ handler: @escaping (Any, [NSKeyValueChangeKey: Any]) -> Void) {
        self.handler = handler
        super.init()
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        if let object, let change { handler(object, change) }
    }
}

private protocol OptionalObservationValue {
    static var nullValue: Any { get }
}

extension Optional: OptionalObservationValue {
    fileprivate static var nullValue: Any { Self.none as Any }
}

private func observationValue<Value>(_ value: Any?) -> Value? {
    if value == nil || value is NSNull, let optional = Value.self as? any OptionalObservationValue.Type {
        return .some(optional.nullValue as! Value)
    }
    guard let value else { return nil }
    return value as? Value
}

private func observationPath(_ path: AnyKeyPath) -> String {
    guard let name = path._kvcKeyPathString else {
        preconditionFailure("Key-value observation requires a key path with a KVC string")
    }
    return name
}

extension _KeyValueCodingAndObserving {
    @preconcurrency
    public func observe<Value>(
        _ keyPath: KeyPath<Self, Value>,
        options: NSKeyValueObservingOptions = [],
        changeHandler: @escaping @Sendable (Self, NSKeyValueObservedChange<Value>) -> Void
    ) -> NSKeyValueObservation {
        let root = self as! NSObject
        let customization = originalKVOClass(root) as? any NSKeyValueObservingCustomization.Type
        let observer = KeyPathObserver { object, dictionary in
            let kind = NSKeyValueChange(rawValue: (dictionary[.kindKey] as! NSNumber).uintValue)!
            changeHandler(object as! Self, NSKeyValueObservedChange(
                kind: kind,
                newValue: observationValue(dictionary[.newKey]),
                oldValue: observationValue(dictionary[.oldKey]),
                indexes: dictionary[.indexesKey] as? IndexSet,
                isPrior: (dictionary[.notificationIsPriorKey] as? NSNumber)?.boolValue ?? false
            ))
        }
        let observation = NSKeyValueObservation(observer: observer)
        observation.start(root, path: observationPath(keyPath), options: options,
                          automatic: customization?.automaticallyNotifiesObservers(for: keyPath),
                          dependencies: customization?.keyPathsAffectingValue(for: keyPath).map(observationPath) ?? [])
        return observation
    }

    public func willChangeValue<Value>(for keyPath: KeyPath<Self, Value>) {
        (self as! NSObject).willChangeValue(forKey: observationPath(keyPath))
    }

    public func willChange<Value>(_ changeKind: NSKeyValueChange, valuesAt indexes: IndexSet, for keyPath: KeyPath<Self, Value>) {
        (self as! NSObject).willChange(changeKind, valuesAt: indexes, forKey: observationPath(keyPath))
    }

    public func willChangeValue<Value>(for keyPath: KeyPath<Self, Value>, withSetMutation mutation: NSKeyValueSetMutationKind,
                                       using set: Set<Value>) where Value: Hashable {
        (self as! NSObject).willChangeValue(forKey: observationPath(keyPath), withSetMutation: mutation, using: Set(set.map(AnyHashable.init)))
    }

    public func didChangeValue<Value>(for keyPath: KeyPath<Self, Value>) {
        (self as! NSObject).didChangeValue(forKey: observationPath(keyPath))
    }

    public func didChange<Value>(_ changeKind: NSKeyValueChange, valuesAt indexes: IndexSet, for keyPath: KeyPath<Self, Value>) {
        (self as! NSObject).didChange(changeKind, valuesAt: indexes, forKey: observationPath(keyPath))
    }

    public func didChangeValue<Value>(for keyPath: KeyPath<Self, Value>, withSetMutation mutation: NSKeyValueSetMutationKind,
                                      using set: Set<Value>) where Value: Hashable {
        (self as! NSObject).didChangeValue(forKey: observationPath(keyPath), withSetMutation: mutation, using: Set(set.map(AnyHashable.init)))
    }
}
