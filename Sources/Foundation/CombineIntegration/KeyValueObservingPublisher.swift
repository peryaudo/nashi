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
        NSObject.KeyValueObservingPublisher(object: self, keyPath: keyPath, options: options)
    }
}

@available(iOS 13.0, *)
extension NSObject {
    public struct KeyValueObservingPublisher<Subject, Value>: Equatable where Subject: NSObject {
        public let object: Subject
        public let keyPath: KeyPath<Subject, Value>
        public let options: NSKeyValueObservingOptions

        public init(object: Subject, keyPath: KeyPath<Subject, Value>, options: NSKeyValueObservingOptions) {
            self.object = object
            self.keyPath = keyPath
            self.options = options
        }

        public static func == (lhs: NSObject.KeyValueObservingPublisher<Subject, Value>, rhs: NSObject.KeyValueObservingPublisher<Subject, Value>) -> Bool {
            lhs.object === rhs.object && lhs.keyPath == rhs.keyPath && lhs.options == rhs.options
        }
    }
}

@available(iOS 13.0, *)
extension NSObject.KeyValueObservingPublisher {
    public func didChange() -> Publishers.Map<NSObject.KeyValueObservingPublisher<Subject, Value>, Void> {
        map { _ in () }
    }
}

@available(iOS 13.0, *)
extension NSObject.KeyValueObservingPublisher: Combine.Publisher {
    public typealias Output = Value
    public typealias Failure = Never

    public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Value {
        let subscription = IntegrationSubscription(subscriber, description: "KVOSubscription",
                                                   retainsInitial: options.contains(.initial), consumesEmptyRequest: true)
        let path = ObservationPublisherPath(keyPath)
        let observation = object.observe(keyPath, options: options) { [weak subscription] object, _ in
            subscription?.offer(object[keyPath: path.keyPath])
        }
        subscription.onCancel { observation.invalidate() }
        subscriber.receive(subscription: subscription)
    }
}

private struct ObservationPublisherPath<Subject, Value>: @unchecked Sendable {
    let keyPath: KeyPath<Subject, Value>

    init(_ keyPath: KeyPath<Subject, Value>) {
        self.keyPath = keyPath
    }
}
