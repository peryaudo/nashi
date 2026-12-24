// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_SHA256(_ r: Recorder) {
    func conforms<H: HashFunction>(_: H.Type) {}
    func digests<D: CryptoKit.Digest>(_: D.Type) {}
    func sendable<T: Sendable>(_: T.Type) {}
    conforms(SHA256.self)
    sendable(SHA256.self)
    digests(SHA256Digest.self)
    sendable(SHA256Digest.self)
    let same: SHA256.Digest.Type = SHA256Digest.self
    _ = same
    let _: () -> Void = {
        let _: Int = SHA256.byteCount
        let _: Int = SHA256.blockByteCount
        var hasher = SHA256()
        let _: (UnsafeRawBufferPointer) -> Void = { hasher.update(bufferPointer: $0) }
        let value: SHA256Digest = hasher.finalize()
        let _: Int = SHA256Digest.byteCount
        let _: String = value.description
        var other = Hasher()
        value.hash(into: &other)
        let _: Int = value.withUnsafeBytes { $0.count }
        let _: any ContiguousBytes = value
        let _: any CustomStringConvertible = value
        let _: any Hashable = value
        let _: [UInt8] = value.filter { _ in true }
    }
    r.record("compiled", true)
}
