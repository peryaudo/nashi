// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_insert_range_half_open_3(_ r: Recorder) {
    let lower: Unicode.Scalar = "x"
    let upper: Unicode.Scalar = "z"
    let range = lower..<upper
    var set = CharacterSet(charactersIn: "")
    set.insert(charactersIn: range)
    r.record("endpoints", [set.contains(lower), set.contains(upper)])
    r.record("empty", set.isEmpty)
}
