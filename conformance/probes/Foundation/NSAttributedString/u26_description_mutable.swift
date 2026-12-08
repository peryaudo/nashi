// SPDX-License-Identifier: Apache-2.0
// U26: description of a mutable "ab" with k holding the Swift String "v".
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

func probe_Foundation_NSAttributedString_u26_description_mutable(_ r: Recorder) {
    r.record("text", NSMutableAttributedString(string: "ab", attributes: [key("k"): "v"]).description)
}
