// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_q3_starts_with_mark(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("\u{301}ab")
    r.record("at_0", rng(s.rangeOfComposedCharacterSequence(at: 0)))
    r.record("at_1", rng(s.rangeOfComposedCharacterSequence(at: 1)))
}
