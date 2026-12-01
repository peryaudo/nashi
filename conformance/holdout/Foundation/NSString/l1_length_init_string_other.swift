// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts: [String] = ["x", "\u{1F44D}\u{1F3FD}", "\u{AC00}", "\u{1100}\u{1161}", "\u{0}", "o\u{308}\u{301}"]
    r.record("lengths", texts.map { ns($0).length })
}
