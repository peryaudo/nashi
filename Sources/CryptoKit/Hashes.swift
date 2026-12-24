// SPDX-License-Identifier: Apache-2.0
// The hash functions and HMAC: docs/spec/CryptoKit/Hashes.md.

import Foundation
internal import CNashiCrypto
internal import NashiRuntime

/// The state of one of libcrypto's message digests.
private final class DigestContext {
    let pointer: OpaquePointer

    init(_ pointer: OpaquePointer?) {
        guard let pointer else { fatalError("CryptoKit: libcrypto made no message digest") }
        self.pointer = pointer
    }

    deinit { nashi_digest_destroy(pointer) }
}

/// The input a hash function has taken so far. A copy goes on by itself.
private struct DigestState: @unchecked Sendable {
    private var context: DigestContext

    init(_ algorithm: nashi_digest_algorithm) {
        context = DigestContext(nashi_digest_create(algorithm))
    }

    mutating func update(_ buffer: UnsafeRawBufferPointer) {
        if !isKnownUniquelyReferenced(&context) { context = DigestContext(nashi_digest_copy(context.pointer)) }
        guard nashi_digest_update(context.pointer, buffer.baseAddress, buffer.count) else {
            fatalError("CryptoKit: libcrypto refused the input")
        }
    }

    /// The digest of the input so far; more input may follow.
    func digest(byteCount: Int) -> [UInt8] {
        [UInt8](unsafeUninitializedCapacity: byteCount) { bytes, count in
            count = nashi_digest_finish(context.pointer, bytes.baseAddress, byteCount)
            guard count == byteCount else { fatalError("CryptoKit: libcrypto gave no message digest") }
        }
    }
}

private func hexadecimal(_ bytes: [UInt8]) -> String {
    let digits = Array("0123456789abcdef")
    return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
}

/// Equality of secrets in a time that depends on their lengths alone. Nothing equals no bytes: the
/// oracle answers false for two empty keys.
private func sameBytes<L: ContiguousBytes, R: ContiguousBytes>(_ lhs: L, _ rhs: R) -> Bool {
    lhs.withUnsafeBytes { left in
        rhs.withUnsafeBytes { right in
            guard left.count == right.count, !left.isEmpty else { return false }
            return zip(left, right).reduce(0) { $0 | ($1.0 ^ $1.1) } == 0
        }
    }
}

private func contiguous<D: DataProtocol>(_ data: D) -> [UInt8] { [UInt8](data) }

@preconcurrency
public protocol HashFunction: Sendable {
    static var blockByteCount: Int { get }
    associatedtype Digest: CryptoKit.Digest
    init()
    mutating func update(bufferPointer: UnsafeRawBufferPointer)
    func finalize() -> Digest
}

extension HashFunction {
    public static func hash<D: DataProtocol>(data: D) -> Digest {
        var function = Self()
        function.update(data: data)
        return function.finalize()
    }

    public mutating func update<D: DataProtocol>(data: D) {
        for region in data.regions {
            region.withUnsafeBytes { update(bufferPointer: $0) }
        }
    }
}

@preconcurrency
public protocol Digest: ContiguousBytes, CustomStringConvertible, Hashable, Sendable, Sequence where Element == UInt8 {
    static var byteCount: Int { get }
}

extension Digest {
    public static func == (lhs: Self, rhs: Self) -> Bool { sameBytes(lhs, rhs) }
    public static func == <D: DataProtocol>(lhs: Self, rhs: D) -> Bool { sameBytes(lhs, contiguous(rhs)) }
    public var description: String { nashiUnimplemented("Digest.description") }
    public func makeIterator() -> Array<UInt8>.Iterator { withUnsafeBytes { [UInt8]($0) }.makeIterator() }
}

public struct SHA256: HashFunction {
    public typealias Digest = SHA256Digest
    public static let byteCount: Int = 32
    public static let blockByteCount: Int = 64
    private var state = DigestState(NASHI_DIGEST_SHA256)
    public init() {}
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) { state.update(bufferPointer) }
    public func finalize() -> SHA256Digest { SHA256Digest(bytes: state.digest(byteCount: Self.byteCount)) }
}

public struct SHA256Digest: CryptoKit.Digest {
    fileprivate let bytes: [UInt8]
    public static var byteCount: Int { SHA256.byteCount }
    public var description: String { "SHA256 digest: \(hexadecimal(bytes))" }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        try bytes.withUnsafeBytes(body)
    }
}

public struct SHA384: HashFunction {
    public typealias Digest = SHA384Digest
    public static let byteCount: Int = 48
    public static let blockByteCount: Int = 128
    private var state = DigestState(NASHI_DIGEST_SHA384)
    public init() {}
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) { state.update(bufferPointer) }
    public func finalize() -> SHA384Digest { SHA384Digest(bytes: state.digest(byteCount: Self.byteCount)) }
}

public struct SHA384Digest: CryptoKit.Digest {
    fileprivate let bytes: [UInt8]
    public static var byteCount: Int { SHA384.byteCount }
    public var description: String { "SHA384 digest: \(hexadecimal(bytes))" }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        try bytes.withUnsafeBytes(body)
    }
}

public struct SHA512: HashFunction {
    public typealias Digest = SHA512Digest
    public static let byteCount: Int = 64
    public static let blockByteCount: Int = 128
    private var state = DigestState(NASHI_DIGEST_SHA512)
    public init() {}
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) { state.update(bufferPointer) }
    public func finalize() -> SHA512Digest { SHA512Digest(bytes: state.digest(byteCount: Self.byteCount)) }
}

public struct SHA512Digest: CryptoKit.Digest {
    fileprivate let bytes: [UInt8]
    public static var byteCount: Int { SHA512.byteCount }
    public var description: String { "SHA512 digest: \(hexadecimal(bytes))" }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        try bytes.withUnsafeBytes(body)
    }
}

public enum Insecure: Sendable {}

extension Insecure {
    public struct SHA1: HashFunction {
        public typealias Digest = Insecure.SHA1Digest
        public static let byteCount: Int = 20
        public static let blockByteCount: Int = 64
        private var state = DigestState(NASHI_DIGEST_SHA1)
        public init() {}
        public mutating func update(bufferPointer: UnsafeRawBufferPointer) { state.update(bufferPointer) }
        public func finalize() -> Insecure.SHA1Digest { Insecure.SHA1Digest(bytes: state.digest(byteCount: Self.byteCount)) }
    }

    public struct SHA1Digest: CryptoKit.Digest {
        fileprivate let bytes: [UInt8]
        public static var byteCount: Int { SHA1.byteCount }
        public var description: String { "SHA1 digest: \(hexadecimal(bytes))" }
        public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
        public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
            try bytes.withUnsafeBytes(body)
        }
    }

    public struct MD5: HashFunction {
        public typealias Digest = Insecure.MD5Digest
        public static let byteCount: Int = 16
        public static let blockByteCount: Int = 64
        private var state = DigestState(NASHI_DIGEST_MD5)
        public init() {}
        public mutating func update(bufferPointer: UnsafeRawBufferPointer) { state.update(bufferPointer) }
        public func finalize() -> Insecure.MD5Digest { Insecure.MD5Digest(bytes: state.digest(byteCount: Self.byteCount)) }
    }

    public struct MD5Digest: CryptoKit.Digest {
        fileprivate let bytes: [UInt8]
        public static var byteCount: Int { MD5.byteCount }
        public var description: String { "MD5 digest: \(hexadecimal(bytes))" }
        public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
        public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
            try bytes.withUnsafeBytes(body)
        }
    }
}

public struct SymmetricKeySize: Sendable {
    public let bitCount: Int
    public init(bitCount: Int) {
        guard bitCount > 0, bitCount % 8 == 0 else { fatalError("SymmetricKeySize: bitCount must be a positive multiple of 8") }
        self.bitCount = bitCount
    }

    public static var bits128: SymmetricKeySize { SymmetricKeySize(bitCount: 128) }
    public static var bits192: SymmetricKeySize { SymmetricKeySize(bitCount: 192) }
    public static var bits256: SymmetricKeySize { SymmetricKeySize(bitCount: 256) }
}

public struct SymmetricKey: ContiguousBytes, Sendable {
    private let bytes: [UInt8]

    public init<D: ContiguousBytes>(data: D) { bytes = data.withUnsafeBytes { [UInt8]($0) } }

    public init(size: SymmetricKeySize) {
        var generator = SystemRandomNumberGenerator()
        bytes = (0..<size.bitCount / 8).map { _ in UInt8.random(in: .min ... .max, using: &generator) }
    }

    public var bitCount: Int { bytes.count * 8 }

    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        try bytes.withUnsafeBytes(body)
    }
}

extension SymmetricKey: Equatable {
    public static func == (lhs: SymmetricKey, rhs: SymmetricKey) -> Bool { sameBytes(lhs, rhs) }
}

public struct HMAC<H: HashFunction>: Sendable {
    public typealias Key = SymmetricKey
    public typealias MAC = HashedAuthenticationCode<H>
    private var inner: H
    private let outerPad: [UInt8]

    public init(key: SymmetricKey) {
        var block = key.withUnsafeBytes { [UInt8]($0) }
        if block.count > H.blockByteCount {
            block = H.hash(data: block).withUnsafeBytes { [UInt8]($0) }
        }
        block += repeatElement(0, count: max(0, H.blockByteCount - block.count))
        inner = H()
        inner.update(data: block.map { $0 ^ 0x36 })
        outerPad = block.map { $0 ^ 0x5c }
    }

    public mutating func update<D: DataProtocol>(data: D) { inner.update(data: data) }

    public func finalize() -> MAC {
        var outer = H()
        outer.update(data: outerPad)
        inner.finalize().withUnsafeBytes { outer.update(bufferPointer: $0) }
        return MAC(bytes: outer.finalize().withUnsafeBytes { [UInt8]($0) })
    }
    public static func authenticationCode<D: DataProtocol>(for data: D, using key: SymmetricKey) -> MAC {
        var hmac = Self(key: key)
        hmac.update(data: data)
        return hmac.finalize()
    }
    public static func isValidAuthenticationCode<D: DataProtocol>(
        _ authenticationCode: MAC, authenticating authenticatedData: D, using key: SymmetricKey
    ) -> Bool {
        sameBytes(authenticationCode, Self.authenticationCode(for: authenticatedData, using: key))
    }
    public static func isValidAuthenticationCode(
        _ mac: MAC, authenticating bufferPointer: UnsafeRawBufferPointer, using key: SymmetricKey
    ) -> Bool {
        sameBytes(mac, Self.authenticationCode(for: bufferPointer, using: key))
    }
    public static func isValidAuthenticationCode<C: ContiguousBytes, D: DataProtocol>(
        _ authenticationCode: C, authenticating authenticatedData: D, using key: SymmetricKey
    ) -> Bool {
        sameBytes(authenticationCode, Self.authenticationCode(for: authenticatedData, using: key))
    }
}

@preconcurrency
public protocol MessageAuthenticationCode: ContiguousBytes, CustomStringConvertible, Hashable, Sendable, Sequence
where Element == UInt8 {
    var byteCount: Int { get }
}

extension MessageAuthenticationCode {
    public static func == (lhs: Self, rhs: Self) -> Bool { sameBytes(lhs, rhs) }
    public static func == <D: DataProtocol>(lhs: Self, rhs: D) -> Bool { sameBytes(lhs, contiguous(rhs)) }
    public var description: String { nashiUnimplemented("MessageAuthenticationCode.description") }
    public func makeIterator() -> Array<UInt8>.Iterator { withUnsafeBytes { [UInt8]($0) }.makeIterator() }
}

public struct HashedAuthenticationCode<H: HashFunction>: MessageAuthenticationCode, Sendable {
    fileprivate let bytes: [UInt8]
    public var byteCount: Int { bytes.count }
    public var description: String { "HMAC with \(H.self): \(hexadecimal(bytes))" }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        try bytes.withUnsafeBytes(body)
    }
}
