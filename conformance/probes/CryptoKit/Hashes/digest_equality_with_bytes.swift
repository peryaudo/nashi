// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_digest_equality_with_bytes(_ r: Recorder) {
    let digest = SHA256.hash(data: Data("abc".utf8))
    let bytes = Array(digest)
    var changed = bytes
    changed[bytes.count - 1] ^= 1
    r.record("same", digest == bytes)
    r.record("sameData", digest == Data(bytes))
    r.record("oneByteChanged", digest == changed)
    r.record("prefix", digest == Array(bytes.dropLast()))
    r.record("longer", digest == bytes + [0])
    r.record("empty", digest == [UInt8]())
}
