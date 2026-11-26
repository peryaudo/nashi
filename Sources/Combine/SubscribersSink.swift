// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Subscribers {
    /// A subscriber that requests an unlimited number of values and runs closures.
    public final class Sink<Input, Failure>: Subscriber, Cancellable, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible where Failure: Error {
        public var receiveValue: (Input) -> Void {
            nashiUnimplemented("Subscribers.Sink.receiveValue")
        }

        public var receiveCompletion: (Subscribers.Completion<Failure>) -> Void {
            nashiUnimplemented("Subscribers.Sink.receiveCompletion")
        }

        public init(receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void, receiveValue: @escaping (Input) -> Void) {
            nashiUnimplemented("Subscribers.Sink.init(receiveCompletion:receiveValue:)")
        }

        public func receive(subscription: any Subscription) {
            nashiUnimplemented("Subscribers.Sink.receive(subscription:)")
        }

        public func receive(_ value: Input) -> Subscribers.Demand {
            nashiUnimplemented("Subscribers.Sink.receive(_:)")
        }

        public func receive(completion: Subscribers.Completion<Failure>) {
            nashiUnimplemented("Subscribers.Sink.receive(completion:)")
        }

        public func cancel() {
            nashiUnimplemented("Subscribers.Sink.cancel()")
        }

        public var description: String {
            nashiUnimplemented("Subscribers.Sink.description")
        }

        public var customMirror: Mirror {
            nashiUnimplemented("Subscribers.Sink.customMirror")
        }

        public var playgroundDescription: Any {
            nashiUnimplemented("Subscribers.Sink.playgroundDescription")
        }
    }
}

extension Publisher {
    /// Attaches a sink made of the two closures and returns its cancellable.
    public func sink(receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void, receiveValue: @escaping (Output) -> Void) -> AnyCancellable {
        nashiUnimplemented("Publisher.sink(receiveCompletion:receiveValue:)")
    }
}

extension Publisher where Failure == Never {
    /// Attaches a sink made of the value closure to a publisher that cannot fail.
    public func sink(receiveValue: @escaping (Output) -> Void) -> AnyCancellable {
        nashiUnimplemented("Publisher.sink(receiveValue:)")
    }
}
