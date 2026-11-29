// SPDX-License-Identifier: Apache-2.0

/// A type that encodes a value into one output.
public protocol TopLevelEncoder {
    associatedtype Output

    func encode<T>(_ value: T) throws -> Self.Output where T: Encodable
}
