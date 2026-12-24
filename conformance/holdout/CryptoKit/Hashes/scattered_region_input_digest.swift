// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_scattered_region_input_digest(_ r: Recorder) {
    struct Pieces: DataProtocol {
        let regions: [[UInt8]]
        var startIndex: Int { 0 }
        var endIndex: Int { regions.reduce(0) { $0 + $1.count } }
        subscript(position: Int) -> UInt8 { regions.flatMap { $0 }[position] }
    }
    func hex<S: Sequence>(_ bytes: S) -> String where S.Element == UInt8 {
        let digits = Array("0123456789abcdef")
        return String(bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] })
    }
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let bytes = pattern(300)
    let regions = Pieces(regions: [0..<1, 1..<129, 129..<130, 130..<300].map { Array(bytes[$0]) })
    r.record("sha512", hex(SHA512.hash(data: regions)))
    r.record("repeated", hex(SHA256.hash(data: repeatElement(UInt8(0x61), count: 129))))
    var hasher = Insecure.SHA1()
    hasher.update(data: regions)
    r.record("sha1", hex(hasher.finalize()))
}
