// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Subscribers {
    /// The end of publishing: normal, or with an error.
    @frozen public enum Completion<Failure> where Failure: Error {
        case finished
        case failure(Failure)
    }
}

extension Subscribers.Completion: Sendable {}

extension Subscribers.Completion: Equatable where Failure: Equatable {
    public static func == (lhs: Subscribers.Completion<Failure>, rhs: Subscribers.Completion<Failure>) -> Bool {
        nashiUnimplemented("Subscribers.Completion.==(_:_:)")
    }
}

extension Subscribers.Completion: Hashable where Failure: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("Subscribers.Completion.hash(into:)")
    }
}

extension Subscribers.Completion: Encodable where Failure: Encodable {
    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("Subscribers.Completion.encode(to:)")
    }
}

extension Subscribers.Completion: Decodable where Failure: Decodable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("Subscribers.Completion.init(from:)")
    }
}
