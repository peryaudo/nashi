// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h4_substring_target(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let s = "hello world"
    let sub = s[s.index(s.startIndex, offsetBy: 6)...]
    r.record("inSubstring", rng(NSRange(sub.startIndex..<sub.endIndex, in: sub)))
    r.record("inString", rng(NSRange(sub.startIndex..<sub.endIndex, in: s)))
}
