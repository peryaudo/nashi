// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x2_ranges_across_bridge_other(_ r: Recorder) {
    let s = "x\u{1F44D}\u{1F44D}b"
    let x = s as NSString
    r.record("location", x.range(of: "b").location)
    r.record("characters_before", s.distance(from: s.startIndex, to: s.firstIndex(of: "b")!))
}
