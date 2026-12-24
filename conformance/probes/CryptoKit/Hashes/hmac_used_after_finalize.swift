// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_hmac_used_after_finalize(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    let key = SymmetricKey(data: Data("key".utf8))
    var hmac = HMAC<SHA256>(key: key)
    hmac.update(data: Data("a".utf8))
    let first = hmac.finalize()
    let twice = hmac.finalize()
    hmac.update(data: Data("b".utf8))
    let after = hmac.finalize()
    r.record("first", hex(first))
    r.record("finalizedTwice", hex(twice))
    r.record("afterMore", hex(after))
    r.record("codeOfAB", hex(HMAC<SHA256>.authenticationCode(for: Data("ab".utf8), using: key)))
    r.record("codeOfB", hex(HMAC<SHA256>.authenticationCode(for: Data("b".utf8), using: key)))
}
