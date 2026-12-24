// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_resumed_stream_after_reading(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    var hasher = Insecure.MD5()
    let none = hasher.finalize()
    hasher.update(data: pattern(70))
    let first = hasher.finalize()
    hasher.update(data: pattern(5))
    r.record("none", hex(none))
    r.record("first", hex(first))
    r.record("second", hex(hasher.finalize()))
    var code = HMAC<SHA512>(key: SymmetricKey(data: pattern(5)))
    r.record("codeNone", hex(code.finalize()))
    code.update(data: Data("late".utf8))
    r.record("codeLate", hex(code.finalize()))
}
