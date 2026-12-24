// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_mismatched_digest_comparisons(_ r: Recorder) {
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let digest = Insecure.SHA1.hash(data: pattern(9))
    let bytes = Array(digest)
    var reversed = bytes
    reversed.reverse()
    r.record("same", digest == ArraySlice(bytes))
    r.record("reversed", digest == reversed)
    r.record("shorter", digest == Array(bytes.prefix(1)))
    r.record("doubled", digest == bytes + bytes)
    r.record("againSame", digest == Insecure.SHA1.hash(data: pattern(9)))
    r.record("otherSame", digest == Insecure.SHA1.hash(data: pattern(10)))
    r.record("members", Set([digest, Insecure.SHA1.hash(data: pattern(9)), Insecure.SHA1.hash(data: pattern(10))]).count)
    r.record("walked", digest.map { Int($0) })
}
