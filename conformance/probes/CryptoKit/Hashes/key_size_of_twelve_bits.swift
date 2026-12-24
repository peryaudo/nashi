// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_key_size_of_twelve_bits(_ r: Recorder) {
    r.record("bitCount", SymmetricKeySize(bitCount: 12).bitCount)
}
