// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bitmap_init_NSMutableCharacterSet_valid_plane(_ r: Recorder) {
    var data = Data(repeating: 0, count: 16385)
    data[12] = 2
    data[8192] = 1
    data[8193 + 0xF600 / 8] = 1
    let set = NSMutableCharacterSet(bitmapRepresentation: data)
    let points: [UInt32] = [0, 97, 98, 0x1F600]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
    let result = set.bitmapRepresentation
    r.record("length", result.count)
    r.record("exactRoundTrip", result == data)
    r.record("nonzeroBytes", result.enumerated().compactMap { $0.element == 0 ? nil : [$0.offset, Int($0.element)] })
}
