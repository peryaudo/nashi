// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g3_locationInRange_notfound(_ r: Recorder) {
    r.record("in", NSLocationInRange(NSNotFound, NSRange(location: NSNotFound, length: 0)))
}
