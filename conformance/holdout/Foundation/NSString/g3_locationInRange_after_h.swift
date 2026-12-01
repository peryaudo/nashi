// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g3_locationInRange_after_h(_ r: Recorder) {
    r.record("in", NSLocationInRange(12, NSRange(location: 10, length: 2)))
}
