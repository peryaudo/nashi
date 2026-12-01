// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g3_locationInRange(_ r: Recorder) {
    let x = NSRange(location: 3, length: 4)
    r.record("in", [NSLocationInRange(3, x), NSLocationInRange(6, x), NSLocationInRange(7, x), NSLocationInRange(2, x)])
    r.record("empty", [NSLocationInRange(5, NSRange(location: 5, length: 0)), NSLocationInRange(4, NSRange(location: 5, length: 0))])
    r.record("notfound", NSLocationInRange(NSNotFound, NSRange(location: NSNotFound, length: 0)))
}
