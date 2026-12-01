// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x2_ranges_across_bridge(_ r: Recorder) {
    let s = "\u{1F600}ab"
    let x = s as NSString
    r.record("location", x.range(of: "b").location)
    r.record("characters_before", s.distance(from: s.startIndex, to: s.firstIndex(of: "b")!))
}
