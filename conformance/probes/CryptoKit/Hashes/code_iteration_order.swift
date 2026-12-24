// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_code_iteration_order(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    let key = SymmetricKey(data: Data("key".utf8))
    let code = HMAC<SHA256>.authenticationCode(for: Data("abc".utf8), using: key)
    var iterator = code.makeIterator()
    var taken: [Int] = []
    while let byte = iterator.next() { taken.append(Int(byte)) }
    r.record("iterated", taken)
    r.record("unsafeBytes", code.withUnsafeBytes { hex($0) })
    r.record("byteCount", code.byteCount)
}
