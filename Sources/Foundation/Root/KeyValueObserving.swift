// SPDX-License-Identifier: Apache-2.0
// The Swift part of key-value observing (docs/spec/Foundation/KVO.md). Declared, not implemented
// yet. The shape of `_KeyValueCodingAndObserving`, `NSKeyValueObservation` and
// `NSKeyValueObservedChange` follows the Swift overlay in Apple's swift repository [OSS] of the
// memo; the declarations follow the reference pages.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials
internal import NashiRuntime

extension NSKeyValueChangeKey {
    public static var indexesKey: NSKeyValueChangeKey { nashiUnimplemented("NSKeyValueChangeKey.indexesKey") }
    public static var kindKey: NSKeyValueChangeKey { nashiUnimplemented("NSKeyValueChangeKey.kindKey") }
    public static var newKey: NSKeyValueChangeKey { nashiUnimplemented("NSKeyValueChangeKey.newKey") }
    public static var notificationIsPriorKey: NSKeyValueChangeKey {
        nashiUnimplemented("NSKeyValueChangeKey.notificationIsPriorKey")
    }
    public static var oldKey: NSKeyValueChangeKey { nashiUnimplemented("NSKeyValueChangeKey.oldKey") }
}

extension NSObject {
    public func willChange(_ changeKind: NSKeyValueChange, valuesAt indexes: IndexSet, forKey key: String) {
        nashiUnimplemented("NSObject.willChange(_:valuesAt:forKey:)")
    }

    public func didChange(_ changeKind: NSKeyValueChange, valuesAt indexes: IndexSet, forKey key: String) {
        nashiUnimplemented("NSObject.didChange(_:valuesAt:forKey:)")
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
    internal init(_unimplementedObservationOf object: NSObject) {
        nashiUnimplemented("_KeyValueCodingAndObserving.observe(_:options:changeHandler:)")
    }

    @objc public func invalidate() {
        nashiUnimplemented("NSKeyValueObservation.invalidate()")
    }
}

extension NSKeyValueObservation: @unchecked Sendable {}

extension _KeyValueCodingAndObserving {
    @preconcurrency
    public func observe<Value>(
        _ keyPath: KeyPath<Self, Value>,
        options: NSKeyValueObservingOptions = [],
        changeHandler: @escaping @Sendable (Self, NSKeyValueObservedChange<Value>) -> Void
    ) -> NSKeyValueObservation {
        nashiUnimplemented("_KeyValueCodingAndObserving.observe(_:options:changeHandler:)")
    }

    public func willChangeValue<Value>(for keyPath: KeyPath<Self, Value>) {
        nashiUnimplemented("_KeyValueCodingAndObserving.willChangeValue(for:)")
    }

    public func willChange<Value>(_ changeKind: NSKeyValueChange, valuesAt indexes: IndexSet, for keyPath: KeyPath<Self, Value>) {
        nashiUnimplemented("_KeyValueCodingAndObserving.willChange(_:valuesAt:for:)")
    }

    public func willChangeValue<Value>(for keyPath: KeyPath<Self, Value>, withSetMutation mutation: NSKeyValueSetMutationKind,
                                       using set: Set<Value>) where Value: Hashable {
        nashiUnimplemented("_KeyValueCodingAndObserving.willChangeValue(for:withSetMutation:using:)")
    }

    public func didChangeValue<Value>(for keyPath: KeyPath<Self, Value>) {
        nashiUnimplemented("_KeyValueCodingAndObserving.didChangeValue(for:)")
    }

    public func didChange<Value>(_ changeKind: NSKeyValueChange, valuesAt indexes: IndexSet, for keyPath: KeyPath<Self, Value>) {
        nashiUnimplemented("_KeyValueCodingAndObserving.didChange(_:valuesAt:for:)")
    }

    public func didChangeValue<Value>(for keyPath: KeyPath<Self, Value>, withSetMutation mutation: NSKeyValueSetMutationKind,
                                      using set: Set<Value>) where Value: Hashable {
        nashiUnimplemented("_KeyValueCodingAndObserving.didChangeValue(for:withSetMutation:using:)")
    }
}
