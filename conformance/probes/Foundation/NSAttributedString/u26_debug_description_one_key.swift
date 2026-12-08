// SPDX-License-Identifier: Apache-2.0
// U26: debugDescription of "ab" with k holding the Swift String "v".
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

func probe_Foundation_NSAttributedString_u26_debug_description_one_key(_ r: Recorder) {
    r.record("text", NSAttributedString(string: "ab", attributes: [key("k"): "v"]).debugDescription)
}
