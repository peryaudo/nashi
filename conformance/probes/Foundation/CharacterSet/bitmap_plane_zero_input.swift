// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bitmap_plane_zero_input(_ r: Recorder) {
    var data = Data(repeating: 0, count: 16385)
    data[12] = 2
    data[8193 + 0xF600 / 8] = 1
    let bmp = CharacterSet(bitmapRepresentation: Data(data.prefix(8192)))
    r.record("bmpContainsA", bmp.contains("a"))
    r.record("supplementaryPlaneByte", Int(data[8192]))
}
