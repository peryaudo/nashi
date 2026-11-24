// SPDX-License-Identifier: Apache-2.0
// Interaction: a for-in loop over a Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_for_in_sum(_ r: Recorder) {
    var sum = 0
    for b in Data([10, 20, 30]) { sum += Int(b) }
    r.record("sum", sum)
}
