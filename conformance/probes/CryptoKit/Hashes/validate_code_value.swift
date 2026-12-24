// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_validate_code_value(_ r: Recorder) {
    let key = SymmetricKey(data: Data("key".utf8))
    let wrongKey = SymmetricKey(data: Data("kez".utf8))
    let message = Data("message".utf8)
    let changedMessage = Data("messagf".utf8)
    let code = HMAC<SHA256>.authenticationCode(for: message, using: key)

    r.record("right", HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: message, using: key))
    r.record("wrongKey", HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: message, using: wrongKey))
    r.record("changedData", HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: changedMessage, using: key))
}
