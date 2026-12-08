// SPDX-License-Identifier: Apache-2.0
// U23: isEqual(_:) of two attributed strings of the same content made apart.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSAttributedString_u23_isequal_attributed(_ r: Recorder) {
    let a = NSAttributedString(string: "abc", attributes: [key("k"): num(1)])
    let b = NSAttributedString(string: "abc", attributes: [key("k"): num(1)])
    r.record("equal", a.isEqual(b))
}
