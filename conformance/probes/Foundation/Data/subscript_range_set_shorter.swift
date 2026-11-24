// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: assigning fewer bytes than the range holds.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_set_shorter(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d[1..<4] = Data([9])
    r.record("bytes", Array(d))
}
