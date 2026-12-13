// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h5_upper_inside_pair(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let s = "a😀b"
    let inside = s.utf16.index(s.startIndex, offsetBy: 2)
    r.record("range", rng(NSRange(s.startIndex..<inside, in: s)))
}
