// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g3_locationInRange_empty(_ r: Recorder) {
    r.record("in", NSLocationInRange(5, NSRange(location: 5, length: 0)))
}
