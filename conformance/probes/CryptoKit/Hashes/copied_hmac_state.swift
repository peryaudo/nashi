// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_copied_hmac_state(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    let key = SymmetricKey(data: Data("key".utf8))
    var original = HMAC<SHA256>(key: key)
    original.update(data: Data("shared".utf8))
    var copy = original
    original.update(data: Data("left".utf8))
    copy.update(data: Data("right".utf8))
    r.record("original", hex(original.finalize()))
    r.record("copy", hex(copy.finalize()))
    r.record("sharedLeft", hex(HMAC<SHA256>.authenticationCode(for: Data("sharedleft".utf8), using: key)))
    r.record("sharedRight", hex(HMAC<SHA256>.authenticationCode(for: Data("sharedright".utf8), using: key)))
}
