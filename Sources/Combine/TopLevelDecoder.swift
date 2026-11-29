// SPDX-License-Identifier: Apache-2.0

/// A type that decodes a value from one input.
public protocol TopLevelDecoder {
    associatedtype Input

    func decode<T>(_ type: T.Type, from: Self.Input) throws -> T where T: Decodable
}
