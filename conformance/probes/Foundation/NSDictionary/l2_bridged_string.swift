// SPDX-License-Identifier: Apache-2.0
// L2: a precomposed key looked up with its decomposed form (bridged, Swift String): found or not.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_l2_bridged_string(_ r: Recorder) {
    let swift: [String: Int] = ["\u{E9}": 1]
    let d = swift as NSDictionary
    let v = d.object(forKey: "e\u{301}" as String)
    r.record("found", v != nil)
}
