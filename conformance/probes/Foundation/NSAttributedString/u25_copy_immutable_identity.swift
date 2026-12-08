// SPDX-License-Identifier: Apache-2.0
// U25: copy() of an immutable attributed string is the same object or not.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSAttributedString_u25_copy_immutable_identity(_ r: Recorder) {
    let a = NSAttributedString(string: "abc", attributes: [key("k"): num(1)])
    let c = a.copy() as AnyObject
    r.record("same", c === a)
}
