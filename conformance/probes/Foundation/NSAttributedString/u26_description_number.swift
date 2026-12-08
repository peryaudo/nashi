// SPDX-License-Identifier: Apache-2.0
// U26: description of "ab" with k holding NSNumber(value: 1).
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSAttributedString_u26_description_number(_ r: Recorder) {
    r.record("text", NSAttributedString(string: "ab", attributes: [key("k"): num(1)]).description)
}
