// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_empty_parts(_ r: Recorder) {
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func parts<H: HashFunction>(_: H.Type) -> [String] {
        let none = H()
        var emptyData = H()
        emptyData.update(data: Data())
        var emptyArray = H()
        emptyArray.update(data: [UInt8]())
        var nilBuffer = H()
        nilBuffer.update(bufferPointer: UnsafeRawBufferPointer(start: nil, count: 0))
        var between = H()
        between.update(data: Data("ab".utf8))
        between.update(data: Data())
        between.update(data: Data("c".utf8))
        return [hex(none.finalize()), hex(emptyData.finalize()), hex(emptyArray.finalize()),
                hex(nilBuffer.finalize()), hex(between.finalize())]
    }
    r.record("sha256", parts(SHA256.self))
    r.record("md5", parts(Insecure.MD5.self))
}
