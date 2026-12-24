// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_hmac_parts_match_one_call(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let key = SymmetricKey(data: pattern(32))
    let bytes = pattern(200)
    var none = HMAC<SHA256>(key: key)
    none.update(data: Data())
    var parts = HMAC<SHA256>(key: key)
    for range in [0..<63, 63..<64, 64..<129, 129..<200] { parts.update(data: bytes[range]) }
    r.record("noUpdate", hex(HMAC<SHA256>(key: key).finalize()))
    r.record("emptyUpdate", hex(none.finalize()))
    r.record("emptyOneCall", hex(HMAC<SHA256>.authenticationCode(for: Data(), using: key)))
    r.record("parts", hex(parts.finalize()))
    r.record("oneCall", hex(HMAC<SHA256>.authenticationCode(for: bytes, using: key)))
}
