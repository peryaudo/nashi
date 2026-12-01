// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g3_locationInRange_first(_ r: Recorder) {
    r.record("in", NSLocationInRange(3, NSRange(location: 3, length: 4)))
}
