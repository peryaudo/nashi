// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x2_ranges_across_bridge(_ r: Recorder) {
    let s = "a\u{1F600}b"
    let loc = (s as NSString).range(of: "b").location
    r.record("location", loc)
    r.record("characters_before", s.firstIndex(of: "b").map { s.distance(from: s.startIndex, to: $0) } ?? -1)
}
