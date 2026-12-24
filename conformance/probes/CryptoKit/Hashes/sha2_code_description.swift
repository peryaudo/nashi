// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_sha2_code_description(_ r: Recorder) {
    let key = SymmetricKey(data: Data("key".utf8))
    let message = Data("abc".utf8)
    let code = HMAC<SHA256>.authenticationCode(for: message, using: key)
    r.record("sha256", code.description)
    r.record("sha256Interpolation", "<\(code)>")
    r.record("sha384", HMAC<SHA384>.authenticationCode(for: message, using: key).description)
    r.record("sha512", HMAC<SHA512>.authenticationCode(for: message, using: key).description)
}
