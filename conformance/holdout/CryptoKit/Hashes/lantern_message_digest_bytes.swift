// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_lantern_message_digest_bytes(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    let text = Data("The quick brown fox jumps over the lazy dog".utf8)
    r.record("sha256", hex(SHA256.hash(data: text)))
    r.record("sha384", hex(SHA384.hash(data: text)))
    r.record("sha512", hex(SHA512.hash(data: text)))
    r.record("sha1", hex(Insecure.SHA1.hash(data: text)))
    r.record("md5", hex(Insecure.MD5.hash(data: text)))
}
