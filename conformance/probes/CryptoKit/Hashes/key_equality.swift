// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_key_equality(_ r: Recorder) {
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let bytes = pattern(32)
    var lastChanged = bytes
    lastChanged[31] ^= 1
    let key = SymmetricKey(data: bytes)
    r.record("sameBytes", key == SymmetricKey(data: Data(bytes)))
    r.record("lastByteDiffers", key == SymmetricKey(data: lastChanged))
    r.record("prefix", key == SymmetricKey(data: Array(bytes.dropLast())))
    r.record("emptyKeys", SymmetricKey(data: Data()) == SymmetricKey(data: [UInt8]()))
}
