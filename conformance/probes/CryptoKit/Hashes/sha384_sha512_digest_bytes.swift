// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_sha384_sha512_digest_bytes(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    r.record("sha384Empty", hex(SHA384.hash(data: Data())))
    r.record("sha384Long", hex(SHA384.hash(data: pattern(1000))))
    r.record("sha512Empty", hex(SHA512.hash(data: Data())))
    r.record("sha512Long", hex(SHA512.hash(data: pattern(1000))))
}
