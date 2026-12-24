// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_key_size_constants(_ r: Recorder) {
    r.record("bits128", SymmetricKeySize.bits128.bitCount)
    r.record("bits192", SymmetricKeySize.bits192.bitCount)
    r.record("bits256", SymmetricKeySize.bits256.bitCount)
}
