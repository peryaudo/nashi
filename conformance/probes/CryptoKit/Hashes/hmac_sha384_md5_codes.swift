// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_hmac_sha384_md5_codes(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    let key = SymmetricKey(data: Data("Jefe".utf8))
    let message = Data("what do ya want for nothing?".utf8)
    r.record("sha384", hex(HMAC<SHA384>.authenticationCode(for: message, using: key)))
    r.record("md5", hex(HMAC<Insecure.MD5>.authenticationCode(for: message, using: key)))
    r.record("sha384EmptyMessage", hex(HMAC<SHA384>.authenticationCode(for: Data(), using: key)))
    r.record("md5EmptyMessage", hex(HMAC<Insecure.MD5>.authenticationCode(for: Data(), using: key)))
}
