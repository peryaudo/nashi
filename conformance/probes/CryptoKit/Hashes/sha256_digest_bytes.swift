// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_sha256_digest_bytes(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    r.record("empty", hex(SHA256.hash(data: Data())))
    r.record("abc", hex(SHA256.hash(data: Data("abc".utf8))))
    r.record("long", hex(SHA256.hash(data: pattern(1000))))
}
