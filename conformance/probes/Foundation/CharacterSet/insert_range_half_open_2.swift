// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_insert_range_half_open_2(_ r: Recorder) {
    let lower: Unicode.Scalar = "\u{1F600}"
    let upper: Unicode.Scalar = "\u{1F602}"
    let range = lower..<upper
    var set = CharacterSet(charactersIn: "")
    set.insert(charactersIn: range)
    r.record("endpoints", [set.contains(lower), set.contains(upper)])
    r.record("empty", set.isEmpty)
}
