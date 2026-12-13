// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h4_substring_target_h(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let s = "🎈alpha beta"
    let sub = s[s.firstIndex(of: "b")!...]
    r.record("inSubstring", rng(NSRange(sub.startIndex..<sub.endIndex, in: sub)))
    r.record("inString", rng(NSRange(sub.startIndex..<sub.endIndex, in: s)))
}
