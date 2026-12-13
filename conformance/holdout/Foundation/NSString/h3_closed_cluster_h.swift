// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h3_closed_cluster_h(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let s = "ab👨‍👩‍👧cd"
    let i = s.index(s.startIndex, offsetBy: 2)
    r.record("range", rng(NSRange(i...i, in: s)))
}
