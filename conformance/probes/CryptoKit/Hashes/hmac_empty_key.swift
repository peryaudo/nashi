// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_hmac_empty_key(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    let key = SymmetricKey(data: [UInt8]())
    r.record("bitCount", key.bitCount)
    r.record("sha256", hex(HMAC<SHA256>.authenticationCode(for: Data("abc".utf8), using: key)))
    r.record("sha512", hex(HMAC<SHA512>.authenticationCode(for: Data(), using: key)))
}
