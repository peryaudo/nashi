// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the first index of the advanced value.
import Foundation
import ProbeKit

func probe_Foundation_Data_advanced_by_start_index(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let a = d.advanced(by: 2)
    r.record("startIndex", a.startIndex)
    r.record("endIndex", a.endIndex)
}
