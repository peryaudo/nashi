// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_digest_iteration_order(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    let digest = SHA256.hash(data: Data("abc".utf8))
    var iterator = digest.makeIterator()
    var taken: [Int] = []
    while let byte = iterator.next() { taken.append(Int(byte)) }
    r.record("iterated", taken)
    r.record("sequence", hex(digest))
    r.record("unsafeBytes", digest.withUnsafeBytes { hex($0) })
    r.record("secondPass", hex(Array(digest)))
}
