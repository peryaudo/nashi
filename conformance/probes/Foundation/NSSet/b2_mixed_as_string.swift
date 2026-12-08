// SPDX-License-Identifier: Apache-2.0
// B2: NSSet(array: [str("a"), num(1)]) cast as? Set<String>: is nil and the count.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_b2_mixed_as_string(_ r: Recorder) {
    let s = NSSet(array: [str("a"), num(1)])
    let x = s as? Set<String>
    r.record("is_nil", x == nil)
    r.record("count", x?.count)
}
