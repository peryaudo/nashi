// SPDX-License-Identifier: Apache-2.0
// The hash functions and HMAC: docs/spec/CryptoKit/Hashes.md.

import Foundation
internal import NashiRuntime

@preconcurrency
public protocol HashFunction: Sendable {
    static var blockByteCount: Int { get }
    associatedtype Digest: CryptoKit.Digest
    init()
    mutating func update(bufferPointer: UnsafeRawBufferPointer)
    func finalize() -> Digest
}

extension HashFunction {
    public static func hash<D: DataProtocol>(data: D) -> Digest { nashiUnimplemented("HashFunction.hash(data:)") }
    public mutating func update<D: DataProtocol>(data: D) { nashiUnimplemented("HashFunction.update(data:)") }
}

@preconcurrency
public protocol Digest: ContiguousBytes, CustomStringConvertible, Hashable, Sendable, Sequence where Element == UInt8 {
    static var byteCount: Int { get }
}

extension Digest {
    public static func == (lhs: Self, rhs: Self) -> Bool { nashiUnimplemented("Digest.==(_:_:)") }
    public static func == <D: DataProtocol>(lhs: Self, rhs: D) -> Bool { nashiUnimplemented("Digest.==(_:_:)") }
    public var description: String { nashiUnimplemented("Digest.description") }
    public func makeIterator() -> Array<UInt8>.Iterator { nashiUnimplemented("Digest.makeIterator()") }
}

public struct SHA256: HashFunction {
    public typealias Digest = SHA256Digest
    public static var byteCount: Int { nashiUnimplemented("SHA256.byteCount") }
    public static var blockByteCount: Int { nashiUnimplemented("SHA256.blockByteCount") }
    public init() { nashiUnimplemented("SHA256.init()") }
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) { nashiUnimplemented("SHA256.update(bufferPointer:)") }
    public func finalize() -> SHA256Digest { nashiUnimplemented("SHA256.finalize()") }
}

public struct SHA256Digest: CryptoKit.Digest {
    public static var byteCount: Int { nashiUnimplemented("SHA256Digest.byteCount") }
    public var description: String { nashiUnimplemented("SHA256Digest.description") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("SHA256Digest.hash(into:)") }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        nashiUnimplemented("SHA256Digest.withUnsafeBytes(_:)")
    }
}

public struct SHA384: HashFunction {
    public typealias Digest = SHA384Digest
    public static var byteCount: Int { nashiUnimplemented("SHA384.byteCount") }
    public static var blockByteCount: Int { nashiUnimplemented("SHA384.blockByteCount") }
    public init() { nashiUnimplemented("SHA384.init()") }
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) { nashiUnimplemented("SHA384.update(bufferPointer:)") }
    public func finalize() -> SHA384Digest { nashiUnimplemented("SHA384.finalize()") }
}

public struct SHA384Digest: CryptoKit.Digest {
    public static var byteCount: Int { nashiUnimplemented("SHA384Digest.byteCount") }
    public var description: String { nashiUnimplemented("SHA384Digest.description") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("SHA384Digest.hash(into:)") }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        nashiUnimplemented("SHA384Digest.withUnsafeBytes(_:)")
    }
}

public struct SHA512: HashFunction {
    public typealias Digest = SHA512Digest
    public static var byteCount: Int { nashiUnimplemented("SHA512.byteCount") }
    public static var blockByteCount: Int { nashiUnimplemented("SHA512.blockByteCount") }
    public init() { nashiUnimplemented("SHA512.init()") }
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) { nashiUnimplemented("SHA512.update(bufferPointer:)") }
    public func finalize() -> SHA512Digest { nashiUnimplemented("SHA512.finalize()") }
}

public struct SHA512Digest: CryptoKit.Digest {
    public static var byteCount: Int { nashiUnimplemented("SHA512Digest.byteCount") }
    public var description: String { nashiUnimplemented("SHA512Digest.description") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("SHA512Digest.hash(into:)") }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        nashiUnimplemented("SHA512Digest.withUnsafeBytes(_:)")
    }
}

public enum Insecure: Sendable {}

extension Insecure {
    public struct SHA1: HashFunction {
        public typealias Digest = Insecure.SHA1Digest
        public static var byteCount: Int { nashiUnimplemented("Insecure.SHA1.byteCount") }
        public static var blockByteCount: Int { nashiUnimplemented("Insecure.SHA1.blockByteCount") }
        public init() { nashiUnimplemented("Insecure.SHA1.init()") }
        public mutating func update(bufferPointer: UnsafeRawBufferPointer) { nashiUnimplemented("Insecure.SHA1.update(bufferPointer:)") }
        public func finalize() -> Insecure.SHA1Digest { nashiUnimplemented("Insecure.SHA1.finalize()") }
    }

    public struct SHA1Digest: CryptoKit.Digest {
        public static var byteCount: Int { nashiUnimplemented("Insecure.SHA1Digest.byteCount") }
        public var description: String { nashiUnimplemented("Insecure.SHA1Digest.description") }
        public func hash(into hasher: inout Hasher) { nashiUnimplemented("Insecure.SHA1Digest.hash(into:)") }
        public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
            nashiUnimplemented("Insecure.SHA1Digest.withUnsafeBytes(_:)")
        }
    }

    public struct MD5: HashFunction {
        public typealias Digest = Insecure.MD5Digest
        public static var byteCount: Int { nashiUnimplemented("Insecure.MD5.byteCount") }
        public static var blockByteCount: Int { nashiUnimplemented("Insecure.MD5.blockByteCount") }
        public init() { nashiUnimplemented("Insecure.MD5.init()") }
        public mutating func update(bufferPointer: UnsafeRawBufferPointer) { nashiUnimplemented("Insecure.MD5.update(bufferPointer:)") }
        public func finalize() -> Insecure.MD5Digest { nashiUnimplemented("Insecure.MD5.finalize()") }
    }

    public struct MD5Digest: CryptoKit.Digest {
        public static var byteCount: Int { nashiUnimplemented("Insecure.MD5Digest.byteCount") }
        public var description: String { nashiUnimplemented("Insecure.MD5Digest.description") }
        public func hash(into hasher: inout Hasher) { nashiUnimplemented("Insecure.MD5Digest.hash(into:)") }
        public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
            nashiUnimplemented("Insecure.MD5Digest.withUnsafeBytes(_:)")
        }
    }
}

public struct SymmetricKeySize: Sendable {
    public let bitCount: Int
    public init(bitCount: Int) { nashiUnimplemented("SymmetricKeySize.init(bitCount:)") }
    public static var bits128: SymmetricKeySize { nashiUnimplemented("SymmetricKeySize.bits128") }
    public static var bits192: SymmetricKeySize { nashiUnimplemented("SymmetricKeySize.bits192") }
    public static var bits256: SymmetricKeySize { nashiUnimplemented("SymmetricKeySize.bits256") }
}

public struct SymmetricKey: ContiguousBytes, Sendable {
    public init<D: ContiguousBytes>(data: D) { nashiUnimplemented("SymmetricKey.init(data:)") }
    public init(size: SymmetricKeySize) { nashiUnimplemented("SymmetricKey.init(size:)") }
    public var bitCount: Int { nashiUnimplemented("SymmetricKey.bitCount") }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        nashiUnimplemented("SymmetricKey.withUnsafeBytes(_:)")
    }
}

extension SymmetricKey: Equatable {
    public static func == (lhs: SymmetricKey, rhs: SymmetricKey) -> Bool { nashiUnimplemented("SymmetricKey.==(_:_:)") }
}

public struct HMAC<H: HashFunction>: Sendable {
    public typealias Key = SymmetricKey
    public typealias MAC = HashedAuthenticationCode<H>
    public init(key: SymmetricKey) { nashiUnimplemented("HMAC.init(key:)") }
    public mutating func update<D: DataProtocol>(data: D) { nashiUnimplemented("HMAC.update(data:)") }
    public func finalize() -> MAC { nashiUnimplemented("HMAC.finalize()") }
    public static func authenticationCode<D: DataProtocol>(for data: D, using key: SymmetricKey) -> MAC {
        nashiUnimplemented("HMAC.authenticationCode(for:using:)")
    }
    public static func isValidAuthenticationCode<D: DataProtocol>(
        _ authenticationCode: MAC, authenticating authenticatedData: D, using key: SymmetricKey
    ) -> Bool {
        nashiUnimplemented("HMAC.isValidAuthenticationCode(_:authenticating:using:)")
    }
    public static func isValidAuthenticationCode(
        _ mac: MAC, authenticating bufferPointer: UnsafeRawBufferPointer, using key: SymmetricKey
    ) -> Bool {
        nashiUnimplemented("HMAC.isValidAuthenticationCode(_:authenticating:using:)")
    }
    public static func isValidAuthenticationCode<C: ContiguousBytes, D: DataProtocol>(
        _ authenticationCode: C, authenticating authenticatedData: D, using key: SymmetricKey
    ) -> Bool {
        nashiUnimplemented("HMAC.isValidAuthenticationCode(_:authenticating:using:)")
    }
}

@preconcurrency
public protocol MessageAuthenticationCode: ContiguousBytes, CustomStringConvertible, Hashable, Sendable, Sequence
where Element == UInt8 {
    var byteCount: Int { get }
}

extension MessageAuthenticationCode {
    public static func == (lhs: Self, rhs: Self) -> Bool { nashiUnimplemented("MessageAuthenticationCode.==(_:_:)") }
    public static func == <D: DataProtocol>(lhs: Self, rhs: D) -> Bool { nashiUnimplemented("MessageAuthenticationCode.==(_:_:)") }
    public var description: String { nashiUnimplemented("MessageAuthenticationCode.description") }
    public func makeIterator() -> Array<UInt8>.Iterator { nashiUnimplemented("MessageAuthenticationCode.makeIterator()") }
}

public struct HashedAuthenticationCode<H: HashFunction>: MessageAuthenticationCode, Sendable {
    public var byteCount: Int { nashiUnimplemented("HashedAuthenticationCode.byteCount") }
    public var description: String { nashiUnimplemented("HashedAuthenticationCode.description") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("HashedAuthenticationCode.hash(into:)") }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        nashiUnimplemented("HashedAuthenticationCode.withUnsafeBytes(_:)")
    }
}
