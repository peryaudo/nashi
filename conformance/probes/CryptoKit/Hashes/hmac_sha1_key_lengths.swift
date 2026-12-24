// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_hmac_sha1_key_lengths(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let message = pattern(100)
    for length in [1, 20, 63, 64, 65, 200] {
        let key = SymmetricKey(data: [UInt8](repeating: 0xa5, count: length))
        r.record("key\(length)", hex(HMAC<Insecure.SHA1>.authenticationCode(for: message, using: key)))
    }
}
