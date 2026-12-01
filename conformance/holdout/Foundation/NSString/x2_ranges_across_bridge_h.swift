// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x2_ranges_across_bridge_h(_ r: Recorder) {
    let s = "\u{1F680}\u{1F680}z"
    let loc = (s as NSString).range(of: "z").location
    r.record("location", loc)
    r.record("characters_before", s.firstIndex(of: "z").map { s.distance(from: s.startIndex, to: $0) } ?? -1)
}
