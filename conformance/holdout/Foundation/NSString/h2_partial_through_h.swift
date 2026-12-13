// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h2_partial_through_h(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let s = "日本🎈語"
    let i = s.firstIndex(of: "🎈")!
    r.record("range", rng(NSRange(...i, in: s)))
}
