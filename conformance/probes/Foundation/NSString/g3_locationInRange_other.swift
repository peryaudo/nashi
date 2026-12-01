// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g3_locationInRange_other(_ r: Recorder) {
    let x = NSRange(location: 0, length: 1)
    r.record("in", [NSLocationInRange(0, x), NSLocationInRange(0, x), NSLocationInRange(1, x), NSLocationInRange(-1, x)])
    r.record("empty", [NSLocationInRange(0, NSRange(location: 0, length: 0)), NSLocationInRange(1, NSRange(location: 0, length: 0))])
    r.record("notfound", NSLocationInRange(NSNotFound, NSRange(location: NSNotFound, length: 0)))
}
