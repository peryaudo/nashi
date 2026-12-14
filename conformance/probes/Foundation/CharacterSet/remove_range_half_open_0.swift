// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_remove_range_half_open_0(_ r: Recorder) {
    let lower: Unicode.Scalar = "a"
    let upper: Unicode.Scalar = "c"
    let range = lower..<upper
    var set = CharacterSet(charactersIn: "ac")
    set.remove(charactersIn: range)
    r.record("endpoints", [set.contains(lower), set.contains(upper)])
    r.record("empty", set.isEmpty)
}
