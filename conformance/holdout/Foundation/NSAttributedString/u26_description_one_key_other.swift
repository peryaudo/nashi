// SPDX-License-Identifier: Apache-2.0
// U26: the behavior of the public probe u26_description_one_key, with other inputs.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

func probe_Foundation_NSAttributedString_u26_description_one_key_other(_ r: Recorder) {
    r.record("text", NSAttributedString(string: "xyz", attributes: [key("q"): "w"]).description)
}
