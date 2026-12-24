// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_uneven_chunk_stream_digest(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let bytes = pattern(777)
    func stream<H: HashFunction>(_: H.Type) -> [String] {
        var hasher = H()
        var start = 0
        var step = 1
        while start < bytes.count {
            let end = min(start + step, bytes.count)
            hasher.update(data: bytes[start..<end])
            start = end
            step = step * 3 + 1
        }
        return [hex(hasher.finalize()), hex(H.hash(data: bytes))]
    }
    r.record("sha256", stream(SHA256.self))
    r.record("sha384", stream(SHA384.self))
    r.record("sha1", stream(Insecure.SHA1.self))
    r.record("md5", stream(Insecure.MD5.self))
}
