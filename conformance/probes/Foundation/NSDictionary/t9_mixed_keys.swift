// SPDX-License-Identifier: Apache-2.0
// T9: description of a dictionary whose keys are "a" and NSNumber(value: 1): the string. May end the process.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t9_mixed_keys(_ r: Recorder) {
    let d = NSDictionary(objects: [num(1), num(2)], forKeys: [str("a"), num(1)])
    r.record("text", d.description)
}
