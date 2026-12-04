// SPDX-License-Identifier: Apache-2.0
// T2: description of a one-entry dictionary whose key is str("1"): the exact string.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t2_key_digit(_ r: Recorder) {
    let d = NSDictionary(objects: [num(1)], forKeys: [str("1")])
    r.record("text", d.description)
}
