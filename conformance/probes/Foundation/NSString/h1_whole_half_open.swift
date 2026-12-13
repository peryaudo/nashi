// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h1_whole_half_open(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let strings = ["", "abc", "e\u{301}x", "a😀b", "🇯🇵"]
    r.record("ranges", strings.map { s in rng(NSRange(s.startIndex..<s.endIndex, in: s)) })
}
