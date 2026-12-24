// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_input_container_kinds(_ r: Recorder) {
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
    let bytes = pattern(150)
    let padded = [9, 9] + bytes + [9]
    let slice = Data(padded)[2..<152]
    let regions = Pieces(regions: [0..<10, 10..<100, 100..<150].map { Array(bytes[$0]) })
    r.record("array", hex(SHA256.hash(data: bytes)))
    r.record("data", hex(SHA256.hash(data: Data(bytes))))
    r.record("dataSlice", hex(SHA256.hash(data: slice)))
    r.record("arraySlice", hex(SHA256.hash(data: padded[2..<152])))
    r.record("regions", hex(SHA256.hash(data: regions)))
    r.record("repeated", hex(SHA256.hash(data: repeatElement(UInt8(7), count: 100))))
    var updated = SHA256()
    updated.update(data: regions)
    r.record("regionsUpdated", hex(updated.finalize()))
}
