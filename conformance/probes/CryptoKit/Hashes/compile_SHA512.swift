// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_SHA512(_ r: Recorder) {
    func conforms<H: HashFunction>(_: H.Type) {}
    func digests<D: CryptoKit.Digest>(_: D.Type) {}
    func sendable<T: Sendable>(_: T.Type) {}
    conforms(SHA512.self)
    sendable(SHA512.self)
    digests(SHA512Digest.self)
    sendable(SHA512Digest.self)
    let same: SHA512.Digest.Type = SHA512Digest.self
    _ = same
    let _: () -> Void = {
        let _: Int = SHA512.byteCount
        let _: Int = SHA512.blockByteCount
        var hasher = SHA512()
        let _: (UnsafeRawBufferPointer) -> Void = { hasher.update(bufferPointer: $0) }
        let value: SHA512Digest = hasher.finalize()
        let _: Int = SHA512Digest.byteCount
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
