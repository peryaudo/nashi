// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_q4_composed_sequences_for_range_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("xo\u{308}\u{1F44D}")
    r.record("mark_alone", rng(s.rangeOfComposedCharacterSequences(for: NSRange(location: 2, length: 1))))
    r.record("mark_and_half", rng(s.rangeOfComposedCharacterSequences(for: NSRange(location: 3, length: 1))))
    r.record("first", rng(s.rangeOfComposedCharacterSequences(for: NSRange(location: 1, length: 1))))
    r.record("empty_inside", rng(s.rangeOfComposedCharacterSequences(for: NSRange(location: 2, length: 0))))
    r.record("empty_at_0", rng(s.rangeOfComposedCharacterSequences(for: NSRange(location: 0, length: 0))))
    r.record("empty_at_length", rng(s.rangeOfComposedCharacterSequences(for: NSRange(location: 5, length: 0))))
    r.record("whole", rng(s.rangeOfComposedCharacterSequences(for: NSRange(location: 0, length: 5))))
}
