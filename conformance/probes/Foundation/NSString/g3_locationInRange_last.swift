// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g3_locationInRange_last(_ r: Recorder) {
    r.record("in", NSLocationInRange(6, NSRange(location: 3, length: 4)))
}
