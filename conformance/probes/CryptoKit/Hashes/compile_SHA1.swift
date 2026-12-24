// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_SHA1(_ r: Recorder) {
    func conforms<H: HashFunction>(_: H.Type) {}
    func digests<D: CryptoKit.Digest>(_: D.Type) {}
    func sendable<T: Sendable>(_: T.Type) {}
    conforms(Insecure.SHA1.self)
    sendable(Insecure.SHA1.self)
    digests(Insecure.SHA1Digest.self)
    sendable(Insecure.SHA1Digest.self)
    let same: Insecure.SHA1.Digest.Type = Insecure.SHA1Digest.self
    _ = same
    let _: () -> Void = {
        let _: Int = Insecure.SHA1.byteCount
        let _: Int = Insecure.SHA1.blockByteCount
        var hasher = Insecure.SHA1()
        let _: (UnsafeRawBufferPointer) -> Void = { hasher.update(bufferPointer: $0) }
        let value: Insecure.SHA1Digest = hasher.finalize()
        let _: Int = Insecure.SHA1Digest.byteCount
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
