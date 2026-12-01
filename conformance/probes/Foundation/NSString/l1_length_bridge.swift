// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_bridge(_ r: Recorder) {
    let texts: [String] = ["", "abc", "\u{E9}", "e\u{301}", "\u{1F600}", "\u{1F1EF}\u{1F1F5}", "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}", "a\u{0}b"]
    r.record("lengths", texts.map { ($0 as NSString).length })
}
