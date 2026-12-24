// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_parts_across_block_insecure(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    func across<H: HashFunction>(_: H.Type, _ block: Int) -> [[String]] {
        [block - 1, block, block + 1].map { length in
            let bytes = pattern(length * 2)
            var whole = H()
            whole.update(data: bytes)
            var parts = H()
            parts.update(data: bytes[0..<length])
            bytes[length...].withUnsafeBytes { parts.update(bufferPointer: $0) }
            return [hex(H.hash(data: bytes)), hex(whole.finalize()), hex(parts.finalize())]
        }
    }

    r.record("sha1", across(Insecure.SHA1.self, 64))
    r.record("md5", across(Insecure.MD5.self, 64))
}
