// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_copied_hasher_state(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    var original = SHA256()
    original.update(data: Data("shared".utf8))
    var copy = original
    original.update(data: Data("left".utf8))
    copy.update(data: Data("right".utf8))
    r.record("original", hex(original.finalize()))
    r.record("copy", hex(copy.finalize()))
    r.record("sharedLeft", hex(SHA256.hash(data: Data("sharedleft".utf8))))
    r.record("sharedRight", hex(SHA256.hash(data: Data("sharedright".utf8))))
}
