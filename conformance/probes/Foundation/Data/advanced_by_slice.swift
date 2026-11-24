// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the amount counts from the first byte of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_advanced_by_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let a = d[2...].advanced(by: 1)
    r.record("bytes", Array(a))
    r.record("startIndex", a.startIndex)
}
