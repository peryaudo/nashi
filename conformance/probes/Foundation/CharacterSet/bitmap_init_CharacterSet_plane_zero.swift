// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bitmap_init_CharacterSet_plane_zero(_ r: Recorder) {
    var data = Data(repeating: 0, count: 16385)
    data[12] = 2
    data[8192] = 1
    data[8193 + 0xF601 / 8] = 2
    let set = CharacterSet(bitmapRepresentation: data)
    let points: [UInt32] = [0, 97, 98, 0x1F600, 0x1F601]
    r.record("membership", points.map { set.contains(Unicode.Scalar($0)!) })
    let result = set.bitmapRepresentation
    r.record("length", result.count)
    r.record("exactRoundTrip", result == data)
    r.record("nonzeroBytes", result.enumerated().compactMap { $0.element == 0 ? nil : [$0.offset, Int($0.element)] })
}
