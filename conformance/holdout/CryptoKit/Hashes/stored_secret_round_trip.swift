// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_stored_secret_round_trip(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let original = SymmetricKey(size: SymmetricKeySize(bitCount: 384))
    let restored = SymmetricKey(data: original.withUnsafeBytes { Data($0) })
    r.record("bitCount", restored.bitCount)
    r.record("equal", original == restored)
    r.record("fresh", original == SymmetricKey(size: SymmetricKeySize(bitCount: 384)))
    let fixed = SymmetricKey(data: pattern(7))
    r.record("fixedBits", fixed.bitCount)
    r.record("fixedBytes", fixed.withUnsafeBytes { hex($0) })
    r.record("zeroedDiffers", SymmetricKey(data: [UInt8](repeating: 0, count: 7)) == fixed)
}
