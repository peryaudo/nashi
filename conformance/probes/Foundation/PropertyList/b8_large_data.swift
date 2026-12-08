// SPDX-License-Identifier: Apache-2.0
// B8: data of 300 bytes beside one string: the offset and reference sizes of the trailer, the object count and the length.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_b8_large_data(_ r: Recorder) {
    let v: [Any] = [Data(repeating: 9, count: 300), "s"]
    let d = try? PropertyListSerialization.data(fromPropertyList: v, format: .binary, options: 0)
    r.record("ok", d != nil)
    guard let d else { return }
    r.record("length", d.count)
    r.record("offset_size", Int(d[d.count - 26]))
    r.record("reference_size", Int(d[d.count - 25]))
    r.record("object_count", d.suffix(24).prefix(8).reduce(0) { $0 << 8 | Int($1) })
}
