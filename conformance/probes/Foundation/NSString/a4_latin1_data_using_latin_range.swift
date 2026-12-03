// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a4_latin1_data_using_latin_range(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    var bytes: [Int] = []
    var counts: [Int] = []
    for u in 0x80...0xFF {
        let d = ns(sc(u)).data(using: NSISOLatin1StringEncoding)
        counts.append(d?.count ?? -1)
        bytes.append(d.map { $0.count == 1 ? Int($0[$0.startIndex]) : -2 } ?? -1)
    }
    r.record("bytes", bytes)
    r.record("counts", counts)
}
