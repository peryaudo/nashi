// SPDX-License-Identifier: Apache-2.0
// Boundary: advancing by one less than the count.
import Foundation
import ProbeKit

func probe_Foundation_Data_advanced_by_all_but_one(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("bytes", Array(d.advanced(by: 2)))
}
