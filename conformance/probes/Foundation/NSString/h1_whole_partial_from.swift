// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h1_whole_partial_from(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let strings = ["", "abc", "e\u{301}x", "a😀b", "🇯🇵"]
    r.record("ranges", strings.map { s in rng(NSRange(s.startIndex..., in: s)) })
}
