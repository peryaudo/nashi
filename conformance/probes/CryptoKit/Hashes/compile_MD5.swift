// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_MD5(_ r: Recorder) {
    func conforms<H: HashFunction>(_: H.Type) {}
    func digests<D: CryptoKit.Digest>(_: D.Type) {}
    func sendable<T: Sendable>(_: T.Type) {}
    conforms(Insecure.MD5.self)
    sendable(Insecure.MD5.self)
    digests(Insecure.MD5Digest.self)
    sendable(Insecure.MD5Digest.self)
    let same: Insecure.MD5.Digest.Type = Insecure.MD5Digest.self
    _ = same
    let _: () -> Void = {
        let _: Int = Insecure.MD5.byteCount
        let _: Int = Insecure.MD5.blockByteCount
        var hasher = Insecure.MD5()
        let _: (UnsafeRawBufferPointer) -> Void = { hasher.update(bufferPointer: $0) }
        let value: Insecure.MD5Digest = hasher.finalize()
        let _: Int = Insecure.MD5Digest.byteCount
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
