// SPDX-License-Identifier: Apache-2.0
// The range subscript gives the bytes of the range.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_get(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    r.record("bytes", Array(d[1..<4]))
}
