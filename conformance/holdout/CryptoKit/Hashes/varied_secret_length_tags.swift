// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_varied_secret_length_tags(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let message = Data("sign this please".utf8)
    func tags<H: HashFunction>(_: H.Type, _ lengths: [Int]) -> [String] {
        lengths.map { hex(HMAC<H>.authenticationCode(for: message, using: SymmetricKey(data: pattern($0)))) }
    }
    r.record("sha256", tags(SHA256.self, [2, 64, 66, 500]))
    r.record("sha384", tags(SHA384.self, [48, 128, 130]))
    r.record("sha512", tags(SHA512.self, [64, 128, 131]))
    r.record("md5", tags(Insecure.MD5.self, [16, 64, 80]))
}
