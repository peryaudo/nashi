// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_forked_stream_keeps_own_bytes(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    var original = SHA512()
    original.update(data: pattern(200))
    var copy = original
    copy.update(data: Data("north".utf8))
    let early = copy.finalize()
    original.update(data: Data("south".utf8))
    let late = original.finalize()
    copy.update(data: Data("east".utf8))
    r.record("copyEarly", hex(early))
    r.record("original", hex(late))
    r.record("copyLater", hex(copy.finalize()))
    let key = SymmetricKey(data: pattern(10))
    var code = HMAC<Insecure.SHA1>(key: key)
    code.update(data: Data("one".utf8))
    var fork = code
    fork.update(data: Data("two".utf8))
    r.record("codeOriginal", hex(code.finalize()))
    r.record("codeFork", hex(fork.finalize()))
}
