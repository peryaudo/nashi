// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with NSNumber(value: 1) and the string "1": count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c4_number_string(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1), str("1")])
    r.record("count", s.count)
}
