// SPDX-License-Identifier: Apache-2.0
// K3: attributes(at:) of "ab" with three made-up keys: their count.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSAttributedString_k3_made_up_keys_dictionary(_ r: Recorder) {
    let s = NSAttributedString(string: "ab", attributes: [key("first"): num(1), key("second"): num(2), key("third"): num(3)])
    r.record("count", s.attributes(at: 1, effectiveRange: nil).count)
}
