// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_random_key_of_size(_ r: Recorder) {
    for size in [SymmetricKeySize.bits128, .bits192, .bits256, SymmetricKeySize(bitCount: 512)] {
        let first = SymmetricKey(size: size)
        let second = SymmetricKey(size: size)
        r.record("size\(size.bitCount)", [first.bitCount, first.withUnsafeBytes { $0.count }])
        r.record("same\(size.bitCount)", first == second)
        r.record("restored\(size.bitCount)", first == SymmetricKey(data: first.withUnsafeBytes { Data($0) }))
    }
}
