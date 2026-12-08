// SPDX-License-Identifier: Apache-2.0
// U22: isEqual(to:) between an immutable and a mutable attributed string of the same content, both ways.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSAttributedString_u22_immutable_vs_mutable(_ r: Recorder) {
    let a = NSAttributedString(string: "abc", attributes: [key("k"): num(1)])
    let b = NSMutableAttributedString(string: "abc", attributes: [key("k"): num(1)])
    r.record("immutable_to_mutable", a.isEqual(to: b))
    r.record("mutable_to_immutable", b.isEqual(to: a))
}
