// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_tampered_tag_is_checked(_ r: Recorder) {
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let key = SymmetricKey(data: pattern(48))
    let message = pattern(90)
    var sender = HMAC<SHA512>(key: key)
    sender.update(data: message[0..<40])
    sender.update(data: message[40...])
    let tag = sender.finalize()
    var flipped = Array(tag)
    flipped[63] ^= 1
    r.record("tagBytes", tag.byteCount)
    r.record("accepted", HMAC<SHA512>.isValidAuthenticationCode(tag, authenticating: message, using: key))
    r.record("acceptedBytes", HMAC<SHA512>.isValidAuthenticationCode(Array(tag), authenticating: message, using: key))
    r.record("flipped", HMAC<SHA512>.isValidAuthenticationCode(flipped, authenticating: message, using: key))
    r.record("half", HMAC<SHA512>.isValidAuthenticationCode(Array(tag.prefix(32)), authenticating: message, using: key))
    r.record("shortData", message.dropLast().withUnsafeBytes {
        HMAC<SHA512>.isValidAuthenticationCode(tag, authenticating: $0, using: key)
    })
    r.record("equalsBytes", tag == Array(tag))
    r.record("equalsFlipped", tag == flipped)
}
