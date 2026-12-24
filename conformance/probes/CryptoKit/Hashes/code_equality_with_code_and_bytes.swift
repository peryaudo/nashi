// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_code_equality_with_code_and_bytes(_ r: Recorder) {
    let key = SymmetricKey(data: Data("key".utf8))
    let code = HMAC<SHA256>.authenticationCode(for: Data("abc".utf8), using: key)
    let again = HMAC<SHA256>.authenticationCode(for: Data("abc".utf8), using: key)
    let other = HMAC<SHA256>.authenticationCode(for: Data("abd".utf8), using: key)
    let bytes = Array(code)
    var changed = bytes
    changed[0] ^= 0x80
    r.record("equalCode", code == again)
    r.record("otherCode", code == other)
    r.record("same", code == bytes)
    r.record("sameData", code == Data(bytes))
    r.record("oneByteChanged", code == changed)
    r.record("prefix", code == Array(bytes.dropLast()))
    r.record("longer", code == bytes + [0])
    r.record("empty", code == [UInt8]())
}
