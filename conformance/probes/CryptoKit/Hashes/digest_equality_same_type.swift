// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_digest_equality_same_type(_ r: Recorder) {
    let first = SHA256.hash(data: Data("abc".utf8))
    let again = SHA256.hash(data: [UInt8]("abc".utf8))
    let other = SHA256.hash(data: Data("abd".utf8))
    r.record("equal", first == again)
    r.record("different", first == other)
    r.record("notEqualOperator", first != other)
}
