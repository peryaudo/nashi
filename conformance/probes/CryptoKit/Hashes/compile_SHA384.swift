// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_SHA384(_ r: Recorder) {
    func conforms<H: HashFunction>(_: H.Type) {}
    func digests<D: CryptoKit.Digest>(_: D.Type) {}
    func sendable<T: Sendable>(_: T.Type) {}
    conforms(SHA384.self)
    sendable(SHA384.self)
    digests(SHA384Digest.self)
    sendable(SHA384Digest.self)
    let same: SHA384.Digest.Type = SHA384Digest.self
    _ = same
    let _: () -> Void = {
        let _: Int = SHA384.byteCount
        let _: Int = SHA384.blockByteCount
        var hasher = SHA384()
        let _: (UnsafeRawBufferPointer) -> Void = { hasher.update(bufferPointer: $0) }
        let value: SHA384Digest = hasher.finalize()
        let _: Int = SHA384Digest.byteCount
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
