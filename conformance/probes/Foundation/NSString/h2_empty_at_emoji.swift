// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h2_empty_at_emoji(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let s = "a😀b"
    let i = s.firstIndex(of: "😀")!
    r.record("range", rng(NSRange(i..<i, in: s)))
}
