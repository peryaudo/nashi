// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_q2_longer_sequences(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let texts: [String] = ["a\u{301}\u{302}", "\u{1F1EF}\u{1F1F5}", "\u{1F1EF}\u{1F1F5}\u{1F1FA}\u{1F1F8}", "\u{1F44D}\u{1F3FD}", "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}", "\r\n", "\u{1100}\u{1161}\u{11A8}"]
    r.record("at_0", texts.map { rng(ns($0).rangeOfComposedCharacterSequence(at: 0)) })
    r.record("at_last", texts.map { rng(ns($0).rangeOfComposedCharacterSequence(at: ns($0).length - 1)) })
}
