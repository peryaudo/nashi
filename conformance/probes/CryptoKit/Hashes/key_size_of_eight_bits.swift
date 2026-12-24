// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_key_size_of_eight_bits(_ r: Recorder) {
    let size = SymmetricKeySize(bitCount: 8)
    r.record("bitCount", size.bitCount)
    r.record("keyBytes", SymmetricKey(size: size).withUnsafeBytes { $0.count })
}
