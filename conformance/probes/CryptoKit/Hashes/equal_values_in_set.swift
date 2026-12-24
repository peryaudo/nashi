// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_equal_values_in_set(_ r: Recorder) {
    let digest = SHA256.hash(data: Data("abc".utf8))
    let again = SHA256.hash(data: Data("abc".utf8))
    let other = SHA256.hash(data: Data("xyz".utf8))
    r.record("equalDigests", Set([digest, again]).count)
    r.record("twoDigests", Set([digest, again, other]).count)
    r.record("containsAgain", Set([digest]).contains(again))
    let key = SymmetricKey(data: Data("key".utf8))
    let code = HMAC<SHA256>.authenticationCode(for: Data("abc".utf8), using: key)
    let codeAgain = HMAC<SHA256>.authenticationCode(for: Data("abc".utf8), using: key)
    r.record("equalCodes", Set([code, codeAgain]).count)
}
