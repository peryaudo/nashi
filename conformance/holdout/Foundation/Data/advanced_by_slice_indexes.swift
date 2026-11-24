// SPDX-License-Identifier: Apache-2.0
// The indexes of an advanced slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_advanced_by_slice_indexes(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6, 7])
    let a = d[1..<6].advanced(by: 3)
    r.record("bytes", Array(a))
    r.record("startIndex", a.startIndex)
    r.record("endIndex", a.endIndex)
}
