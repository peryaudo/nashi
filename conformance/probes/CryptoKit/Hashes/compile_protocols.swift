// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_protocols(_ r: Recorder) {
    func sendable<T: Sendable>(_: T.Type) {}
    func function<H: HashFunction>(_: H.Type) {
        sendable(H.self)
        let _: Int = H.blockByteCount
        var hasher = H.init()
        let _: (UnsafeRawBufferPointer) -> Void = { hasher.update(bufferPointer: $0) }
        hasher.update(data: Data())
        let _: H.Digest = hasher.finalize()
        let _: H.Digest = H.hash(data: Data())
        digest(hasher.finalize())
    }
    func digest<D: CryptoKit.Digest>(_ value: D) {
        sendable(D.self)
        let _: any ContiguousBytes = value
        let _: any CustomStringConvertible = value
        let _: any Hashable = value
        let _: [UInt8] = value.filter { _ in true }
        let _: Int = D.byteCount
        let _: String = value.description
        let _: Bool = value == value
        let _: Bool = value == [UInt8]()
        let _: Array<UInt8>.Iterator = value.makeIterator()
    }
    let _: (SHA256.Type) -> Void = { function($0) }
    r.record("compiled", true)
}
