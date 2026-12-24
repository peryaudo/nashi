// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_validate_code_over_raw_buffer(_ r: Recorder) {
    let key = SymmetricKey(data: Data("key".utf8))
    let wrongKey = SymmetricKey(data: Data("kez".utf8))
    let message = Data("message".utf8)
    let changedMessage = Data("messagf".utf8)
    let code = HMAC<SHA256>.authenticationCode(for: message, using: key)

    func check(_ data: Data, _ with: SymmetricKey) -> Bool {
        [UInt8](data).withUnsafeBytes { raw in
            HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: raw, using: with)
        }
    }
    r.record("right", check(message, key))
    r.record("wrongKey", check(message, wrongKey))
    r.record("changedData", check(changedMessage, key))
}
