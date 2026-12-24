// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_validate_code_as_bytes(_ r: Recorder) {
    let key = SymmetricKey(data: Data("key".utf8))
    let wrongKey = SymmetricKey(data: Data("kez".utf8))
    let message = Data("message".utf8)
    let changedMessage = Data("messagf".utf8)
    let code = HMAC<SHA256>.authenticationCode(for: message, using: key)

    let bytes = Array(code)
    func check(_ candidate: [UInt8], _ data: Data, _ with: SymmetricKey) -> Bool {
        HMAC<SHA256>.isValidAuthenticationCode(candidate, authenticating: data, using: with)
    }
    r.record("right", check(bytes, message, key))
    r.record("rightData", HMAC<SHA256>.isValidAuthenticationCode(Data(bytes), authenticating: message, using: key))
    r.record("wrongKey", check(bytes, message, wrongKey))
    r.record("changedData", check(bytes, changedMessage, key))
    r.record("truncated", check(Array(bytes.dropLast()), message, key))
    r.record("longer", check(bytes + [0], message, key))
    r.record("empty", check([], message, key))
}
