// SPDX-License-Identifier: Apache-2.0
// B8: an array of 260 distinct short strings: the offset and reference sizes of the trailer, the object count and the length.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_b8_three_hundred_strings_other(_ r: Recorder) {
    let v = (0..<260).map { "t\($0)" }
    let d = try? PropertyListSerialization.data(fromPropertyList: v, format: .binary, options: 0)
    r.record("ok", d != nil)
    guard let d else { return }
    r.record("length", d.count)
    r.record("offset_size", Int(d[d.count - 26]))
    r.record("reference_size", Int(d[d.count - 25]))
    r.record("object_count", d.suffix(24).prefix(8).reduce(0) { $0 << 8 | Int($1) })
}
