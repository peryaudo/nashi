// SPDX-License-Identifier: Apache-2.0
// With .anchored a match that only occurs later is not found.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_anchored_no_match(_ r: Recorder) {
    let d = Data([9, 1, 2, 3])
    let x = d.range(of: Data([1, 2]), options: .anchored)
    r.record("isNil", x == nil)
}
