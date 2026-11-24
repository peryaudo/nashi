// SPDX-License-Identifier: Apache-2.0
// With .anchored and .backwards a match that only occurs earlier is not found.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_anchored_backwards_no_match(_ r: Recorder) {
    let d = Data([1, 2, 3, 9])
    let x = d.range(of: Data([2, 3]), options: [.anchored, .backwards])
    r.record("isNil", x == nil)
}
