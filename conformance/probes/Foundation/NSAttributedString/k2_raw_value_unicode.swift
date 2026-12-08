// SPDX-License-Identifier: Apache-2.0
// K2: rawValue of a key made by init(rawValue:) from "k \u{00FC}\u{1F600}".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_k2_raw_value_unicode(_ r: Recorder) {
    let k = NSAttributedString.Key(rawValue: "k \u{00FC}\u{1F600}")
    r.record("same", k.rawValue == "k \u{00FC}\u{1F600}")
}
