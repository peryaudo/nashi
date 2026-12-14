// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bitmap_blocks_duplicate_zero(_ r: Recorder) {
    var data = Data(repeating: 0, count: 32771)
    data[8192] = 2
    data[8193] = 4
    data[16385] = 1
    data[16386] = 1
    data[24578] = 1
    data[24579] = 0
    let set = CharacterSet(bitmapRepresentation: data)
    let scalars: [UInt32] = [0, 0x10000, 0x10001, 0x20002]
    r.record("members", scalars.filter { set.contains(Unicode.Scalar($0)!) })
    let bytes = set.bitmapRepresentation
    r.record("length", bytes.count)
    r.record("planes", stride(from: 8192, to: bytes.count, by: 8193).map { Int(bytes[$0]) })
    r.record("nonzeroBytes", bytes.enumerated().compactMap { $0.element == 0 ? nil : [$0.offset, Int($0.element)] })
}
