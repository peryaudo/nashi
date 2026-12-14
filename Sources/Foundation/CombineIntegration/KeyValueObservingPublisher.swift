// SPDX-License-Identifier: Apache-2.0
// The publisher of a key-value observed property (docs/spec/Combine/FoundationIntegration.md, K1 to K14).
import Combine
import ObjectiveC
internal import NashiRuntime

@available(iOS 13.0, *)
public protocol _KeyValueCodingAndObservingPublishing {}

@available(iOS 13.0, *)
extension NSObject: _KeyValueCodingAndObservingPublishing {}

@available(iOS 13.0, *)
extension _KeyValueCodingAndObservingPublishing where Self: NSObject {
    public func publisher<Value>(for keyPath: KeyPath<Self, Value>, options: NSKeyValueObservingOptions = [.initial, .new]) -> NSObject.KeyValueObservingPublisher<Self, Value> {
        nashiUnimplemented("_KeyValueCodingAndObservingPublishing.publisher(for:options:)")
    }
}

@available(iOS 13.0, *)
extension NSObject {
    public struct KeyValueObservingPublisher<Subject, Value>: Equatable where Subject: NSObject {
        public let object: Subject
        public let keyPath: KeyPath<Subject, Value>
        public let options: NSKeyValueObservingOptions

        public init(object: Subject, keyPath: KeyPath<Subject, Value>, options: NSKeyValueObservingOptions) {
            nashiUnimplemented("NSObject.KeyValueObservingPublisher.init(object:keyPath:options:)")
        }

        public static func == (lhs: NSObject.KeyValueObservingPublisher<Subject, Value>, rhs: NSObject.KeyValueObservingPublisher<Subject, Value>) -> Bool {
            nashiUnimplemented("NSObject.KeyValueObservingPublisher.==(_:_:)")
        }
    }
}

@available(iOS 13.0, *)
extension NSObject.KeyValueObservingPublisher {
    public func didChange() -> Publishers.Map<NSObject.KeyValueObservingPublisher<Subject, Value>, Void> {
        nashiUnimplemented("NSObject.KeyValueObservingPublisher.didChange()")
    }
}

@available(iOS 13.0, *)
extension NSObject.KeyValueObservingPublisher: Combine.Publisher {
    public typealias Output = Value
    public typealias Failure = Never

    public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Value {
        nashiUnimplemented("NSObject.KeyValueObservingPublisher.receive(subscriber:)")
    }
}
