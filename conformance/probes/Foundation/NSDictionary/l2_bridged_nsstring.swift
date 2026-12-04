// SPDX-License-Identifier: Apache-2.0
// L2: a precomposed key looked up with its decomposed form (bridged, NSString): found or not.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l2_bridged_nsstring(_ r: Recorder) {
    let swift: [String: Int] = ["\u{E9}": 1]
    let d = swift as NSDictionary
    let v = d.object(forKey: str("e\u{301}"))
    r.record("found", v != nil)
}
