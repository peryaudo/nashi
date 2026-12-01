// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_q1_composed_sequence_low_half_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    r.record("range", rng(ns("xu\u{308}\u{1F680}y").rangeOfComposedCharacterSequence(at: 4)))
}
