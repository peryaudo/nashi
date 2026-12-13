// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h2_half_open_emoji(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let s = "a😀b"
    let i = s.firstIndex(of: "😀")!
    let j = s.index(after: i)
    r.record("range", rng(NSRange(i..<j, in: s)))
}
