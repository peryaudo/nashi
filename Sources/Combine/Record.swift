// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that plays a recorded series of elements and a completion back to each subscriber.
public struct Record<Output, Failure>: Publisher where Failure: Error {
    public let recording: Record<Output, Failure>.Recording

    public init(record: (inout Record<Output, Failure>.Recording) -> Void) {
        nashiUnimplemented("Record.init(record:)")
    }

    public init(recording: Record<Output, Failure>.Recording) {
        nashiUnimplemented("Record.init(recording:)")
    }

    public init(output: [Output], completion: Subscribers.Completion<Failure>) {
        nashiUnimplemented("Record.init(output:completion:)")
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        nashiUnimplemented("Record.receive(subscriber:)")
    }

    /// A recorded series of elements followed by a completion.
    public struct Recording {
        public typealias Input = Output

        public var output: [Output] {
            nashiUnimplemented("Record.Recording.output")
        }

        public var completion: Subscribers.Completion<Failure> {
            nashiUnimplemented("Record.Recording.completion")
        }

        public init() {
            nashiUnimplemented("Record.Recording.init()")
        }

        public init(output: [Output], completion: Subscribers.Completion<Failure> = .finished) {
            nashiUnimplemented("Record.Recording.init(output:completion:)")
        }

        public mutating func receive(_ input: Record<Output, Failure>.Recording.Input) {
            nashiUnimplemented("Record.Recording.receive(_:)")
        }

        public mutating func receive(completion: Subscribers.Completion<Failure>) {
            nashiUnimplemented("Record.Recording.receive(completion:)")
        }
    }
}

extension Record: Codable where Output: Decodable, Output: Encodable, Failure: Decodable, Failure: Encodable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("Record.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("Record.encode(to:)")
    }
}

extension Record.Recording: Codable where Output: Decodable, Output: Encodable, Failure: Decodable, Failure: Encodable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("Record.Recording.init(from:)")
    }

    public func encode(into encoder: any Encoder) throws {
        nashiUnimplemented("Record.Recording.encode(into:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("Record.Recording.encode(to:)")
    }
}
