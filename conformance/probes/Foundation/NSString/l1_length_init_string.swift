// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts: [String] = ["", "abc", "\u{E9}", "e\u{301}", "\u{1F600}", "\u{1F1EF}\u{1F1F5}", "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}", "a\u{0}b"]
    r.record("lengths", texts.map { ns($0).length })
}
