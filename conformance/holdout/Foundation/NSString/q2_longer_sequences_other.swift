// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_q2_longer_sequences_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let texts: [String] = ["o\u{308}\u{304}\u{323}", "\u{1F1E9}\u{1F1EA}", "\u{1F1E9}\u{1F1EA}\u{1F1EB}\u{1F1F7}", "\u{1F44B}\u{1F3FF}", "\u{1F469}\u{200D}\u{1F4BB}", "\r\n\r\n", "\u{1112}\u{1161}\u{11AB}"]
    r.record("at_0", texts.map { rng(ns($0).rangeOfComposedCharacterSequence(at: 0)) })
    r.record("at_last", texts.map { rng(ns($0).rangeOfComposedCharacterSequence(at: ns($0).length - 1)) })
}
