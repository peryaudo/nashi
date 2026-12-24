// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_hasher_used_after_finalize(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    var hasher = SHA256()
    hasher.update(data: Data("a".utf8))
    let first = hasher.finalize()
    let twice = hasher.finalize()
    hasher.update(data: Data("b".utf8))
    let after = hasher.finalize()
    r.record("first", hex(first))
    r.record("finalizedTwice", hex(twice))
    r.record("afterMore", hex(after))
    r.record("digestOfAB", hex(SHA256.hash(data: Data("ab".utf8))))
    r.record("digestOfB", hex(SHA256.hash(data: Data("b".utf8))))
}
