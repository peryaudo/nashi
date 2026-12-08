// SPDX-License-Identifier: Apache-2.0
// U26: description of "ab" with k = "v" and j = "w" on the whole (the order of the keys).
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

func probe_Foundation_NSAttributedString_u26_description_two_keys(_ r: Recorder) {
    r.record("text", NSAttributedString(string: "ab", attributes: [key("k"): "v", key("j"): "w"]).description)
}
