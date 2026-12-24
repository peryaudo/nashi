// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_key_from_bytes(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    func describe(_ key: SymmetricKey) -> [String] { ["\(key.bitCount)", key.withUnsafeBytes { hex($0) }] }
    r.record("array", describe(SymmetricKey(data: pattern(16))))
    r.record("data", describe(SymmetricKey(data: Data(pattern(3)))))
    r.record("empty", describe(SymmetricKey(data: Data())))
    r.record("digest", describe(SymmetricKey(data: SHA256.hash(data: Data("abc".utf8)))))
}
