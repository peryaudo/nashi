// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g3_locationInRange_last_h(_ r: Recorder) {
    r.record("in", NSLocationInRange(11, NSRange(location: 10, length: 2)))
}
