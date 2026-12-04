// SPDX-License-Identifier: Apache-2.0
// T2: description of a one-entry dictionary whose key is str("\u{E9}"): the exact string.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t2_key_e_acute(_ r: Recorder) {
    let d = NSDictionary(objects: [num(1)], forKeys: [str("\u{E9}")])
    r.record("text", d.description)
    r.record("utf16", Array(d.description.utf16).map { Int($0) })
}
